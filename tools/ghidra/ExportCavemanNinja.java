// Export the actual Ghidra listing and inferred pseudocode. Does not rename by guessed semantics.
// @category CavemanNinja
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.mem.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class ExportCavemanNinja extends GhidraScript {
    static String hex(long v) {return String.format("0x%06x",v);}
    static String clean(String s) {if(s==null)return "";return s.replace('\t',' ').replace('\n',' ').replace('\r',' ');}
    void write(Path p,String s) throws Exception {Files.writeString(p,s,StandardCharsets.UTF_8);}
    String listing(long start,long end) throws Exception {
        StringBuilder b=new StringBuilder("; Exact decoded instructions. Gaps may be data or undecoded bytes.\n");
        InstructionIterator ii=currentProgram.getListing().getInstructions(new AddressSet(toAddr(start),toAddr(end)),true);
        while(ii.hasNext()) {
            Instruction ins=ii.next();
            b.append(hex(ins.getAddress().getOffset())).append("  ");
            byte[] raw=ins.getBytes();
            StringBuilder bytes=new StringBuilder();for(byte v:raw)bytes.append(String.format("%02x",v&255));
            b.append(String.format("%-22s",bytes.toString())).append(ins.toString()).append('\n');
        }
        return b.toString();
    }
    @Override protected void run() throws Exception {
        if(getScriptArgs().length!=1)throw new Exception("Expected output directory");
        Path out=Paths.get(getScriptArgs()[0]); Files.createDirectories(out);
        StringBuilder funcs=new StringBuilder("entry\tname\tbody_addresses\tprototype\n");
        FunctionIterator fi=currentProgram.getFunctionManager().getFunctions(true);
        while(fi.hasNext()) {Function f=fi.next();funcs.append(hex(f.getEntryPoint().getOffset())).append('\t').append(f.getName()).append('\t').append(f.getBody().getNumAddresses()).append('\t').append(clean(f.getPrototypeString(false,false))).append('\n');}
        write(out.resolve("functions.tsv"),funcs.toString());
        StringBuilder vectors=new StringBuilder("vector\tslot\ttarget\n");
        for(int i=0;i<64;i++)vectors.append(i).append('\t').append(hex(i*4)).append('\t').append(hex(currentProgram.getMemory().getInt(toAddr(i*4L))&0xffffffffL)).append('\n');
        write(out.resolve("vectors.tsv"),vectors.toString());
        long[][] ranges={{0x100,0x240},{0x430,0x4b0},{0x0fc0,0x1180},{0x3100,0x31e0},{0x25cb0,0x25eb0},{0x11dc0,0x11e50},{0x22580,0x226e0}};
        for(long[] range:ranges)write(out.resolve(String.format("range_%06x_%06x.asm",range[0],range[1])),listing(range[0],range[1]));
        long[] pcs={0x166,0x100,0xfe4,0x25e0c,0x25e34,0x484,0x315a,0x25d24,0x11e14,0x225ba,0x1148,0x115c};
        StringBuilder selected=new StringBuilder("observed_pc\tfunction_entry\tfunction_name\tboundary_status\n");
        LinkedHashMap<Long,Function> unique=new LinkedHashMap<>();
        for(long pc:pcs) {
            Function f=getFunctionContaining(toAddr(pc));
            selected.append(hex(pc)).append('\t');
            if(f==null) selected.append("none\tnone\tNo containing function inferred; see exact range listing\n");
            else {selected.append(hex(f.getEntryPoint().getOffset())).append('\t').append(f.getName()).append("\tFunction body and prototype inferred by Ghidra; verify against assembly\n");unique.put(f.getEntryPoint().getOffset(),f);}
        }
        write(out.resolve("selected_functions.tsv"),selected.toString());
        StringBuilder incoming=new StringBuilder("function_entry\tfrom_address\treference_type\tfrom_instruction\n");
        for(Function f:unique.values()) {
            ReferenceIterator refs=currentProgram.getReferenceManager().getReferencesTo(f.getEntryPoint());
            while(refs.hasNext()) {
                Reference ref=refs.next();
                Instruction ins=currentProgram.getListing().getInstructionAt(ref.getFromAddress());
                incoming.append(hex(f.getEntryPoint().getOffset())).append('\t').append(ref.getFromAddress()).append('\t').append(ref.getReferenceType()).append('\t').append(ins==null?"":clean(ins.toString())).append('\n');
            }
        }
        write(out.resolve("incoming_references.tsv"),incoming.toString());
        DecompInterface iface=new DecompInterface();
        if(!iface.openProgram(currentProgram))throw new Exception("Native decompiler failed to open program");
        StringBuilder results=new StringBuilder("entry\tname\tcompleted\terror\n");
        try {for(Function f:unique.values()) {
            monitor.checkCancelled();
            long entry=f.getEntryPoint().getOffset();
            String name=String.format("function_%06x",entry);
            StringBuilder asm=new StringBuilder("; "+f.getName()+" body inferred by Ghidra\n");
            AddressRangeIterator ari=f.getBody().getAddressRanges();while(ari.hasNext()){AddressRange ar=ari.next();asm.append(listing(ar.getMinAddress().getOffset(),ar.getMaxAddress().getOffset()));}
            write(out.resolve(name+".asm"),asm.toString());
            DecompileResults dr=iface.decompileFunction(f,25,monitor);
            results.append(hex(entry)).append('\t').append(f.getName()).append('\t').append(dr.decompileCompleted()).append('\t').append(clean(dr.getErrorMessage())).append('\n');
            if(dr.decompileCompleted()&&dr.getDecompiledFunction()!=null)
                write(out.resolve(name+".c"),"/* Ghidra pseudocode; function boundaries, types and calling convention are inferred. Not original C source. */\n"+dr.getDecompiledFunction().getC());
            println("EXPORTED "+hex(entry)+" "+f.getName()+" decompiled="+dr.decompileCompleted());
        }}finally{iface.dispose();}
        write(out.resolve("decompilation.tsv"),results.toString());
        StringBuilder mem=new StringBuilder("name\tstart\tend\tread\twrite\texecute\n");
        for(MemoryBlock b:currentProgram.getMemory().getBlocks())mem.append(b.getName()).append('\t').append(b.getStart()).append('\t').append(b.getEnd()).append('\t').append(b.isRead()).append('\t').append(b.isWrite()).append('\t').append(b.isExecute()).append('\n');
        write(out.resolve("memory_blocks.tsv"),mem.toString());
        println("EXPORT_COMPLETE functions="+currentProgram.getFunctionManager().getFunctionCount()+" instructions="+currentProgram.getListing().getNumInstructions());
    }
}
