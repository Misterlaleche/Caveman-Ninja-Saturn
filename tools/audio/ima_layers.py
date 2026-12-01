"""Stereo WAV IMA blocks: independent FM/rest predictors, SDK-compatible layout.

WAV IMA stores two four-byte predictor headers followed by groups of four
bytes from channel zero and four from channel one. Each group is eight
samples per channel, low nibble first. Jo's signed-halfword delta table
requires the same overflow avoidance as the established mono encoder.
"""
import ctypes
import hashlib
import json
from pathlib import Path
import re
import struct
import subprocess

import numpy as np

from ima import STEPS, INDEX_CHANGE


def encode_wav(samples, rate, align=None):
    source = np.asarray(samples)
    if (source.ndim != 2 or source.shape[1] != 2 or not len(source)
            or not np.issubdtype(source.dtype, np.integer)
            or np.any(source < -32768) or np.any(source > 32767)):
        raise ValueError('Expected nonempty signed PCM16 with exactly two channels')
    if type(rate) is not int or rate <= 0:
        raise ValueError('Invalid sample rate')
    frames = len(source)
    if align is None:
        _, _, align = min(((-frames) % (b-7), abs(b-1024), b)
                          for b in range(64, 4097, 8))
    if type(align) is not int or not 16 <= align <= 4096 or align % 8:
        raise ValueError('Stereo IMA alignment must be 16..4096 and divisible by eight')
    per_block = align - 7
    padding = (-frames) % per_block
    source = np.pad(source, ((0, padding), (0, 0)), mode='edge')
    source = source.astype(np.int32).reshape(-1, per_block, 2)
    pred = source[:, 0, :].copy()
    index = np.searchsorted(STEPS, abs(source[:, 1, :] - pred)).clip(0, 88)
    blocks = np.zeros((len(source), align), np.uint8)
    for c in range(2):
        blocks[:, 4*c] = pred[:, c] & 255
        blocks[:, 4*c+1] = (pred[:, c] >> 8) & 255
        blocks[:, 4*c+2] = index[:, c]
    for pos in range(1, per_block):
        error = source[:, pos, :] - pred
        step = STEPS[index]
        code = np.minimum(abs(error) * 4 // step, 7)
        while True:
            delta = ((step >> 3) + (code >> 2)*step
                     + ((code >> 1) & 1)*(step >> 1) + (code & 1)*(step >> 2))
            overflow = delta > 32767
            if not overflow.any():
                break
            code -= overflow
        pred = (pred + np.where(error < 0, -delta, delta)).clip(-32768, 32767)
        index = (index + INDEX_CHANGE[code]).clip(0, 88)
        nibble = code + 8*(error < 0)
        group, within = divmod(pos-1, 8)
        for c in range(2):
            blocks[:, 8+group*8+c*4+within//2] |= (
                nibble[:, c] << (4*(within % 2))).astype(np.uint8)
    header = struct.pack('<4sI4s4sIHHIIHHHH4sII4sI',
                         b'RIFF', 52+blocks.size, b'WAVE', b'fmt ', 20, 17, 2,
                         rate, rate*align//per_block, align, 4, 2, per_block,
                         b'fact', 4, frames, b'data', blocks.size)
    return header+blocks.tobytes(), align, padding


def decode_blocks(data, align):
    """Decode both channel groups with the pinned SDK's signed table behavior."""
    if (type(align) is not int or not 16 <= align <= 4096 or align % 8
            or not data or len(data) % align):
        raise ValueError('Invalid stereo IMA block dimensions')
    blocks = np.frombuffer(data, np.uint8).reshape(-1, align)
    index = blocks[:, (2, 6)].astype(np.int32)
    if np.any(index > 88) or np.any(blocks[:, (3, 7)]):
        raise ValueError('Invalid stereo IMA block header')
    pred = (blocks[:, (0, 4)].astype(np.int32)
            + 256*blocks[:, (1, 5)].astype(np.int32)).astype(np.int16).astype(np.int32)
    step = STEPS[:, None]
    codes = np.arange(16)
    delta = (step//8 + ((codes & 1) != 0)*(step//4)
             + ((codes & 2) != 0)*(step//2) + ((codes & 4) != 0)*step)
    table = (delta * np.where(codes & 8, -1, 1)).astype(np.int16)
    pcm = np.empty((len(blocks), align-7, 2), dtype='<i2')
    pcm[:, 0, :] = pred
    for pos in range(1, align-7):
        group, within = divmod(pos-1, 8)
        indexes = [8+group*8+c*4+within//2 for c in range(2)]
        code = (blocks[:, indexes] >> (4*(within % 2))) & 15
        pred = (pred + table[index, code]).clip(-32768, 32767)
        pcm[:, pos, :] = pred
        index = (index + INDEX_CHANGE[code & 7]).clip(0, 88)
    return pcm.reshape(-1, 2)


def sdk_decode_blocks(data, align, sdk, output):
    """Compile the unchanged SDK decoder with a host-only output-buffer shim.

    The step table, packed table, decode macro and complete decode function
    come directly from the supplied audio.c. Only stream/ring I/O is replaced.
    This exercises partial decode calls and staging flushes at the SDK's
    actual256-sample capacity; it does not emulate Saturn playback timing.
    """
    if not 16 <= align <= 4096 or align % 8 or not data or len(data) % align:
        raise ValueError('Invalid SDK stereo decode input')
    sdk, output = Path(sdk), Path(output)
    path = sdk/'jo_engine/audio.c'
    source = path.read_text()

    def function(name):
        match = re.search(r'static\s+(?:void|unsigned int)\s+'+name+r'\([^)]*\)\s*\{', source)
        if not match:
            raise ValueError('Missing SDK decoder function: '+name)
        start, pos, depth = match.start(), match.end(), 1
        while depth and pos < len(source):
            depth += (source[pos] == '{') - (source[pos] == '}')
            pos += 1
        if depth:
            raise ValueError('Incomplete SDK decoder function')
        return source[start:pos]

    pieces = []
    for pattern in (r'static const short\s+__jo_audio_ima_steps\[89\]\s*=\s*\{.*?\};',
                    r'static const signed char\s+__jo_audio_ima_index\[8\]\s*=\s*\{.*?\};',
                    r'# define JO_AUDIO_IMA_DECODE\([^\n]*.*?(?=\n\n)'):
        match = re.search(pattern, source, re.S)
        if not match:
            raise ValueError('Missing SDK IMA table or macro')
        pieces.append(match.group())
    pieces.extend((function('jo_audio_ima_tables'), function('jo_audio_music_decode_ima')))
    prefix = r'''
#include <stdint.h>
#include <stddef.h>
#include <string.h>
_Static_assert(sizeof(unsigned int)==4 && sizeof(short)==2,"SDK word sizes");
#define JO_ZERO(x) ((x)=0)
#define JO_MIN(a,b) ((a)<(b)?(a):(b))
#define JO_MAX(a,b) ((a)>(b)?(a):(b))
#define JO_AUDIO_MUSIC_STAGE_SAMPLES 256u
#define JO_AUDIO_MUSIC_BUFFER_SIZE 65536u
#define JO_AUDIO_MUSIC_BUFFER_MASK 65535u
static struct {
 unsigned char buffer[65536];
 unsigned int in,out,block_align,channels,samples_per_block,ima_left,staged;
 int ima_sample[2]; unsigned int ima_index[2];
 const unsigned char *ima_data;
} __jo_audio_music;
static unsigned int __jo_audio_ima_table[89*16];
static unsigned int __jo_audio_music_block[4096/4];
static short __jo_audio_music_stage[2][256];
static int16_t *destination;
static size_t written;
static void jo_audio_music_flush(void) {
 for(unsigned i=0;i<__jo_audio_music.staged;++i)
  for(unsigned c=0;c<2;++c) destination[(written+i)*2+c]=__jo_audio_music_stage[c][i];
 written+=__jo_audio_music.staged; __jo_audio_music.staged=0;
}
'''
    suffix = r'''
int cn_decode_layers(const uint8_t *data,size_t bytes,unsigned align,int16_t *out,size_t frames) {
 if(align<16 || align>4096 || align%8 || bytes%align || frames!=bytes/align*(align-7)) return -1;
 destination=out;written=0;jo_audio_ima_tables();
 for(size_t b=0;b<bytes;b+=align) {
  memset(&__jo_audio_music,0,sizeof(__jo_audio_music));
  memcpy(__jo_audio_music.buffer,data+b,align);
  __jo_audio_music.in=align;__jo_audio_music.block_align=align;
  __jo_audio_music.samples_per_block=align-7;__jo_audio_music.channels=2;
  while(__jo_audio_music.out<__jo_audio_music.in || __jo_audio_music.ima_left) {
   if(!jo_audio_music_decode_ima(17)) return -2;
  }
  jo_audio_music_flush();
 }
 return written==frames?0:-3;
}
'''
    generated = prefix+'\n\n'.join(pieces)+suffix
    output.mkdir(parents=True, exist_ok=True)
    c_file, binary, receipt_file = (output/name for name in ('sdk_decode.c', 'sdk_decode.so', 'sdk_decode.json'))
    digest = hashlib.sha256(generated.encode()).hexdigest()
    if binary.exists():
        receipt = json.loads(receipt_file.read_text())
        if (receipt['generated_sha256'] != digest or hashlib.sha256(c_file.read_bytes()).hexdigest() != digest
                or receipt['binary_sha256'] != hashlib.sha256(binary.read_bytes()).hexdigest()):
            raise ValueError('Existing SDK validation decoder differs')
    else:
        c_file.write_text(generated)
        command = ['cc', '-std=gnu11', '-O2', '-shared', '-fPIC', '-Wall', '-Wextra', '-Werror',
                   str(c_file), '-o', str(binary)]
        result = subprocess.run(command, capture_output=True, text=True)
        (output/'compile.log').write_text(result.stdout+result.stderr)
        if result.returncode:
            raise ValueError('SDK validation decoder compile failed: '+result.stderr)
        receipt = dict(sdk_audio_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                       extracted_sha256=[hashlib.sha256(p.encode()).hexdigest() for p in pieces],
                       generated_sha256=digest, binary_sha256=hashlib.sha256(binary.read_bytes()).hexdigest(),
                       command=command, returncode=result.returncode,
                       scope='Actual SDK decode function, macro and tables; host stream/output shim only.')
        receipt_file.write_text(json.dumps(receipt, indent=2, sort_keys=True)+'\n')
    library = ctypes.CDLL(str(binary.resolve()))
    decode = library.cn_decode_layers
    decode.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_uint, ctypes.c_void_p, ctypes.c_size_t]
    decode.restype = ctypes.c_int
    frames = len(data)//align*(align-7)
    result = np.empty((frames, 2), dtype='<i2')
    encoded = ctypes.create_string_buffer(data)
    status = decode(encoded, len(data), align, result.ctypes.data, frames)
    if status:
        raise ValueError(f'SDK decoder failed: {status}')
    return result
