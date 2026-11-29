// Seed analysis from the ROM's actual MC68000 vectors. No guessed game semantics.
// @category CavemanNinja
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.data.DWordDataType;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.CodeUnit;
import ghidra.program.model.mem.MemoryBlock;
import ghidra.program.model.symbol.SourceType;
import ghidra.program.model.symbol.RefType;
import java.util.LinkedHashMap;

public class PrepareCavemanNinja extends GhidraScript {
    @Override
    protected void run() throws Exception {
        if (!currentProgram.getLanguageID().toString().equals("68000:BE:32:default"))
            throw new Exception("Unexpected processor");
        MemoryBlock rom = currentProgram.getMemory().getBlock(toAddr(0));
        if (rom == null || rom.getSize() != 0xc0000L) throw new Exception("Unexpected ROM size/base");
        rom.setName("maincpu_rom"); rom.setRead(true); rom.setWrite(false); rom.setExecute(true);
        LinkedHashMap<Long,String> entries = new LinkedHashMap<>();
        for (int i=0; i<64; i++) {
            Address slot=toAddr(i*4L);
            long target=currentProgram.getMemory().getInt(slot)&0xffffffffL;
            createData(slot, DWordDataType.dataType);
            String role = i==0 ? "initial_sp" : i==1 ? "reset" : i>=25&&i<=31 ? "irq_level_"+(i-24) : "exception_"+i;
            createLabel(slot, "vector_"+role, true);
            setPlateComment(slot, "MC68000 vector " + i + "; raw ROM value 0x"+Long.toHexString(target));
            println(String.format("VECTOR %02d table=0x%04x target=0x%08x role=%s",i,i*4,target,role));
            if (i>0 && target>=0x100 && target<0xc0000 && (target&1)==0) {
                Address addr=toAddr(target);
                currentProgram.getReferenceManager().addMemoryReference(slot,addr,RefType.DATA,SourceType.USER_DEFINED,0);
                entries.putIfAbsent(target, i==1 ? "entry_reset" : target==0x100 ? "entry_shared_exception" : "entry_"+role);
            }
        }
        for (var entry:entries.entrySet()) {
            Address addr=toAddr(entry.getKey());
            createLabel(addr,entry.getValue(),true);
            currentProgram.getSymbolTable().addExternalEntryPoint(addr);
            boolean decoded=disassemble(addr);
            Function f=getFunctionAt(addr);
            if (f==null) f=createFunction(addr,entry.getValue());
            if (f!=null) setPlateComment(addr,"Function seeded from a raw reset/exception vector; body inferred by Ghidra.");
            println(String.format("SEEDED 0x%06x %s disassembled=%s function=%s",entry.getKey(),entry.getValue(),decoded,f!=null));
        }
    }
}
