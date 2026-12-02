#!/usr/bin/env python3
"""One-off reviewed refactor: move unchanged handler bodies under opcode dispatch."""
from pathlib import Path

source=Path(__file__).resolve().parents[2]/"caveman-r15-hot-dispatch/src/native_hot_control.inc"
text=source.read_text()
start=text.index("static CN_FUSION_NOINLINE int native_hot_run(u16 opcode,unsigned kind)")
end=text.index("static inline int fuse_native_hot_control(void)",start)
original=text[start:end]
markers=["        if(kind>=HOT_MOVE){",
         "        }else if(kind==HOT_MOVEQ){",
         "        }else if(kind==HOT_RTS){",
         "        }else if(kind==HOT_BRANCH || kind==HOT_DBCC){",
         "        }else if(kind==HOT_CONTROL){",
         "        }else if(kind!=HOT_NOP)break;"]
positions=[original.index(marker) for marker in markers]
bodies=[original[a+len(markers[i])+1:b].replace("break;","goto hot_done;")
        for i,(a,b) in enumerate(zip(positions,positions[1:]))]
data,moveq,rts,branch,control=bodies
branch=branch.replace("kind==HOT_DBCC","dbcc")
indent=lambda body:"\n".join("    "+line if line else line for line in body.split("\n"))
prefix=original[:positions[0]].replace("(u16 opcode,unsigned kind)","(u16 opcode)")
commit=original[positions[-1]+len(markers[-1]):]
commit=commit.replace("opcode=native_hot_rom_word(program+pc);kind=native_hot_kind(opcode);\n        if(!kind)break;",
                      "opcode=native_hot_rom_word(program+pc);")
commit=commit.replace("    if(!retired)return 0;","hot_done:\n    if(!retired)return 0;")
dispatch="""        unsigned kind;
        /* Decode the actual opcode directly to its handler. Only the shared
         * data body needs a local discriminator; no kind survives a commit. */
        switch(opcode>>12){
        case 1:case 2:case 3:
            kind=HOT_MOVE;goto hot_data;
        case 0:
            if((opcode&0xffc0u)==0x0800u || (opcode&0xf1c0u)==0x0100u)kind=HOT_BTST;
            else if((opcode&0xff00u)==0x0c00u && (opcode&0xc0u)!=0xc0u)kind=HOT_CMPI;
            else goto hot_done;
            goto hot_data;
        case 7:
            if(opcode&0x100u)goto hot_done;
"""+moveq+"""            break;
        case 4:
            if(opcode==0x4e75u){
"""+indent(rts)+"""                break;
            }
            if(opcode==0x4e71u)break;
            if((opcode&0xffc0u)!=0x4e80u && (opcode&0xffc0u)!=0x4ec0u &&
               (opcode&0xf1c0u)!=0x41c0u)goto hot_done;
            {
"""+indent(control)+"""            }
            break;
        case 5:case 6:{
            unsigned dbcc=(opcode>>12)==5u;
            if(dbcc && (opcode&0xf0f8u)!=0x50c8u)goto hot_done;
"""+branch+"""            break;
        }
        default:goto hot_done;
        }
        goto hot_commit;
hot_data:
        {
"""+data+"""        }
hot_commit:"""
updated=prefix+dispatch+commit
assert updated.count("native_hot_kind(")==0
assert updated.count("native_hot_rom_word(")==original.count("native_hot_rom_word(")
text=text[:start]+updated+text[end:]
text=text.replace("return kind?native_hot_run(opcode,kind):0;","return kind?native_hot_run(opcode):0;")
source.write_text(text)
