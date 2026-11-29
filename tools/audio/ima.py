"""Canonical mono WAV IMA blocks compatible with the pinned Jo Engine decoder."""
import struct

import numpy as np

STEPS = np.array([
    7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,
    80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,
    544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,
    2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,
    9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767
], dtype=np.int32)
INDEX_CHANGE = np.array([-1,-1,-1,-1,2,4,6,8], dtype=np.int32)


def encode_wav(samples, rate):
    """Encode independent blocks in parallel. Minimize endpoint padding first."""
    frames = len(samples)
    padding, _, align = min(((-frames) % (2*b-7), abs(b-512), b)
                            for b in range(32,4097,4))
    per_block = 2*align-7
    source = np.pad(samples,(0,padding),mode='edge').astype(np.int32).reshape(-1,per_block)
    pred = source[:,0].copy()
    index = np.searchsorted(STEPS,abs(source[:,1]-pred)).clip(0,88)
    blocks = np.zeros((len(source),align),np.uint8)
    blocks[:,0] = pred & 255
    blocks[:,1] = (pred >> 8) & 255
    blocks[:,2] = index
    for pos in range(1,per_block):
        error = source[:,pos]-pred
        step = STEPS[index]
        code = np.minimum(abs(error)*4//step,7)
        while True:
            delta = ((step >> 3) + (code >> 2)*step +
                     ((code >> 1)&1)*(step >> 1) + (code&1)*(step >> 2))
            # Jo packs signed deltas in halfwords; prevent wrap on steep transitions.
            overflow = delta > 32767
            if not overflow.any():
                break
            code -= overflow
        pred = (pred + np.where(error<0,-delta,delta)).clip(-32768,32767)
        index = (index+INDEX_CHANGE[code]).clip(0,88)
        nibble = code + 8*(error<0)
        blocks[:,4+(pos-1)//2] |= (nibble << (4*((pos-1)%2))).astype(np.uint8)
    header = struct.pack('<4sI4s4sIHHIIHHHH4sII4sI',
                         b'RIFF',52+blocks.size,b'WAVE',b'fmt ',20,17,1,
                         rate,rate*align//per_block,align,4,2,per_block,
                         b'fact',4,frames,b'data',blocks.size)
    return header+blocks.tobytes(),align,padding


def decode_blocks(data, align):
    """Emulate the mono SDK decode, including its signed halfword table."""
    if align < 8 or align > 4096 or align % 4 or not data or len(data) % align:
        raise ValueError('Invalid IMA block dimensions')
    blocks = np.frombuffer(data,np.uint8).reshape(-1,align)
    index = blocks[:,2].astype(np.int32)
    if np.any(index>88) or np.any(blocks[:,3]):
        raise ValueError('Invalid IMA block header')
    steps = STEPS[:,None]
    codes = np.arange(16)
    delta = (steps//8 + ((codes&1)!=0)*(steps//4) + ((codes&2)!=0)*(steps//2)
             + ((codes&4)!=0)*steps) * np.where(codes&8,-1,1)
    table = delta.astype(np.int16)
    pred = (blocks[:,0].astype(np.int32) + 256*blocks[:,1].astype(np.int32)).astype(np.int16).astype(np.int32)
    pcm = np.empty((len(blocks),2*align-7),dtype='<i2')
    pcm[:,0] = pred
    for pos in range(1,pcm.shape[1]):
        code = (blocks[:,4+(pos-1)//2] >> (4*((pos-1)%2))) & 15
        pred = (pred+table[index,code]).clip(-32768,32767)
        pcm[:,pos] = pred
        index = (index+INDEX_CHANGE[code&7]).clip(0,88)
    return pcm.ravel()
