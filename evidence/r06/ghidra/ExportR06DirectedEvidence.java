// Temporary instruction recovery from explicit original-table targets and observed code PCs.
// Run only with analyzeHeadless -readOnly. Does not write ROM bytes or save the analysis changes.
// Initialization pointers in table 0x8d0 point at DATA and are not disassembled.
// @category CavemanNinja
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class ExportR06DirectedEvidence extends GhidraScript {
    static String hex(long v) {return String.format("0x%06x",v);}
    static String clean(String s){return s==null?"":s.replace('\t',' ').replace('\n',' ').replace('\r',' ');}
    void write(Path p,String s)throws Exception{Files.writeString(p,s,StandardCharsets.UTF_8);}
    String listing(long start,long end)throws Exception{
        StringBuilder b=new StringBuilder("; Directed 68040-superset Ghidra disassembly. MC68000 compatibility requires independent verification; raw bytes exact.\n");
        InstructionIterator it=currentProgram.getListing().getInstructions(new AddressSet(toAddr(start),toAddr(end)),true);
        while(it.hasNext()){
            Instruction ins=it.next();StringBuilder raw=new StringBuilder();
            for(byte q:ins.getBytes())raw.append(String.format("%02x",q&255));
            b.append(String.format("%06x  %-22s%s\n",ins.getAddress().getOffset(),raw,ins));
        }
        return b.toString();
    }
    @Override protected void run()throws Exception{
        Path out=Paths.get(getScriptArgs()[0]);Files.createDirectories(out);
        long[][] tableSeeds={{0x10,0x1bba},{0x08,0x1d5c},{0x0c,0x1e74}};
        StringBuilder seeds=new StringBuilder("entry\tsource\tseed_kind\tdisassembled\tfunction_created\n");
        LinkedHashMap<Long,Function> functions=new LinkedHashMap<>();
        for(long[] q:tableSeeds){
            long table=0x1ae0+q[0];long target=getInt(toAddr(table))&0xffffffffL;
            if(target!=q[1])throw new Exception("Original intro table signature mismatch at "+hex(table));
            boolean decoded=disassemble(toAddr(target));
            Function f=getFunctionAt(toAddr(target));boolean created=false;
            if(f==null){f=createFunction(toAddr(target),null);created=f!=null;}
            seeds.append(hex(target)).append('\t').append(hex(table)).append("\toriginal_intro_dispatch_pointer\t").append(decoded).append('\t').append(created).append('\n');
            if(f!=null)functions.put(target,f);
        }
        long objectEntry=getInt(toAddr(0x336ac+0xca*4))&0xffffffffL;
        if(objectEntry!=0x1cfa2)throw new Exception("Object 0xca dispatch table mismatch");
        boolean objectDecoded=disassemble(toAddr(objectEntry));
        Function objectFunction=getFunctionAt(toAddr(objectEntry));boolean objectCreated=false;
        if(objectFunction==null){objectFunction=createFunction(toAddr(objectEntry),null);objectCreated=objectFunction!=null;}
        seeds.append(hex(objectEntry)).append("\t0x0339d4 (table 0x0336ac + type 0xca * 4)\toriginal_object_dispatch_pointer\t").append(objectDecoded).append('\t').append(objectCreated).append('\n');
        if(objectFunction!=null)functions.put(objectEntry,objectFunction);
        StringBuilder states=new StringBuilder("state_byte\tbranch_slot\tentry\tbranch_bytes\n");
        for(long state=0;state<=0x20;state+=4){
            long slot=0x1d03c+state;
            if((getShort(toAddr(slot))&0xffff)!=0x6000)throw new Exception("Object state BRA.w signature mismatch");
            long target=slot+2+getShort(toAddr(slot+2));
            String branchBytes=String.format("6000%04x",getShort(toAddr(slot+2))&0xffff);
            states.append(String.format("0x%02x\t",state)).append(hex(slot)).append('\t').append(hex(target)).append('\t').append(branchBytes).append('\n');
            boolean decoded=disassemble(toAddr(target));
            Function f=getFunctionAt(toAddr(target));boolean created=false;
            if(f==null){f=createFunction(toAddr(target),null);created=f!=null;}
            seeds.append(hex(target)).append('\t').append(hex(slot)).append("\toriginal_object_state_bra_target\t").append(decoded).append('\t').append(created).append('\n');
            if(f!=null)functions.put(target,f);
        }
        write(out.resolve("object_ca_states.tsv"),states.toString());
        // Direct return sites after the shared sound call. The vector-seeded analysis guessed it as no-return.
        // These are decoded for listing only; no no-return/type metadata is changed.
        for(long pc:new long[]{0x1cfdc,0x1d0a0}){
            boolean decoded=disassemble(toAddr(pc));
            seeds.append(hex(pc)).append("\treturn site after JSR 0x1274\texact_jsr_continuation\t").append(decoded).append("\tfalse\n");
        }
        long[] observed={0x315a,0x326a,0x32f0};
        for(long pc:observed){
            boolean decoded=disassemble(toAddr(pc));
            seeds.append(hex(pc)).append("\tR06 interpreter profile / exact original branch\tobserved_code_address\t").append(decoded).append("\tfalse\n");
            Function f=getFunctionContaining(toAddr(pc));if(f!=null)functions.put(f.getEntryPoint().getOffset(),f);
        }
        write(out.resolve("seeds.tsv"),seeds.toString());
        for(long[] range:new long[][]{{0x1bba,0x1fc0},{0x3100,0x3360},{0x33662,0x336ac},{0x1cfa2,0x1d900}})
            write(out.resolve(String.format("range_%06x_%06x.asm",range[0],range[1])),listing(range[0],range[1]));
        StringBuilder refs=new StringBuilder("target\tfrom\ttype\tinstruction\n");
        for(Function f:functions.values()){
            ReferenceIterator ri=currentProgram.getReferenceManager().getReferencesTo(f.getEntryPoint());
            while(ri.hasNext()){
                Reference r=ri.next();Instruction i=getInstructionAt(r.getFromAddress());
                refs.append(hex(f.getEntryPoint().getOffset())).append('\t').append(hex(r.getFromAddress().getOffset())).append('\t').append(r.getReferenceType()).append('\t').append(i==null?"":clean(i.toString())).append('\n');
            }
        }
        write(out.resolve("incoming_references.tsv"),refs.toString());
        DecompInterface di=new DecompInterface();if(!di.openProgram(currentProgram))throw new Exception("Decompiler unavailable");
        StringBuilder status=new StringBuilder("entry\tname\tcompleted\terror\n");
        try{for(Function f:functions.values()){
            DecompileResults dr=di.decompileFunction(f,20,monitor);
            status.append(hex(f.getEntryPoint().getOffset())).append('\t').append(f.getName()).append('\t').append(dr.decompileCompleted()).append('\t').append(clean(dr.getErrorMessage())).append('\n');
            if(dr.decompileCompleted()&&dr.getDecompiledFunction()!=null)write(out.resolve(String.format("function_%06x.c",f.getEntryPoint().getOffset())),"/* Inferred Ghidra pseudocode, not original source. */\n"+dr.getDecompiledFunction().getC());
        }}finally{di.dispose();}
        write(out.resolve("decompilation.tsv"),status.toString());
        println("R06_DIRECTED_EXPORT_COMPLETE functions="+functions.size());
    }
}
