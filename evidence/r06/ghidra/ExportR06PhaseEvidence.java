// Read-only exports of the acknowledged 68040-superset analysis. No semantic renaming.
// @category CavemanNinja
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class ExportR06PhaseEvidence extends GhidraScript {
    static String hex(long v) { return String.format("0x%06x", v); }
    static String clean(String s) { return s == null ? "" : s.replace('\t', ' ').replace('\n', ' ').replace('\r', ' '); }
    void write(Path p, String s) throws Exception { Files.writeString(p, s, StandardCharsets.UTF_8); }
    @Override protected void run() throws Exception {
        if (getScriptArgs().length != 1) throw new Exception("Expected output directory");
        Path out = Paths.get(getScriptArgs()[0]);
        Files.createDirectories(out);
        long[][] ranges = {{0x440,0x570},{0x800,0xb80},{0x16b0,0x1cc0},{0x33a00,0x33ce0}};
        StringBuilder coverage = new StringBuilder("start\tend_inclusive\tdecoded_instructions\tdecoded_bytes\trange_bytes\n");
        for (long[] r : ranges) {
            String base = String.format("range_%06x_%06x", r[0], r[1]);
            StringBuilder asm = new StringBuilder("; Acknowledged Ghidra 12.2 68040 superset. Verify MC68000 boundaries independently; no ROM changes.\n");
            InstructionIterator it = currentProgram.getListing().getInstructions(new AddressSet(toAddr(r[0]),toAddr(r[1])),true);
            long count = 0, bytes = 0;
            while (it.hasNext()) {
                Instruction ins = it.next();
                StringBuilder raw = new StringBuilder();
                for (byte b : ins.getBytes()) raw.append(String.format("%02x", b & 255));
                asm.append(String.format("%06x  %-22s%s\n", ins.getAddress().getOffset(), raw, ins));
                count++; bytes += Math.min(ins.getLength(), r[1] - ins.getAddress().getOffset() + 1);
            }
            write(out.resolve(base + ".asm"),asm.toString());
            StringBuilder raw = new StringBuilder("; Exact ROM bytes; includes data and bytes not decoded by Ghidra.\n");
            for (long p = r[0]; p <= r[1]; p += 16) {
                raw.append(String.format("%06x ",p));
                for (long q = p; q < p + 16 && q <= r[1]; q++) raw.append(String.format(" %02x",getByte(toAddr(q)) & 255));
                raw.append('\n');
            }
            write(out.resolve(base + ".hex"),raw.toString());
            coverage.append(hex(r[0])).append('\t').append(hex(r[1])).append('\t').append(count).append('\t').append(bytes).append('\t').append(r[1]-r[0]+1).append('\n');
        }
        write(out.resolve("range_coverage.tsv"),coverage.toString());
        long[] pcs={0x440,0x484,0x800,0x8d0,0x9f8,0x16b0,0x17cc,0x184c,0x1bba,0x33a00,0x33aac,0x33aec,0x33af4,0x33b8c,0x33c4e,0x33c74};
        StringBuilder selected=new StringBuilder("requested_address\tfunction_entry\tfunction_name\tstatus\n");
        StringBuilder refs=new StringBuilder("target_address\tfrom_address\treference_type\tfrom_instruction\n");
        LinkedHashMap<Long,Function> unique=new LinkedHashMap<>();
        for (long pc:pcs) {
            Function f=getFunctionContaining(toAddr(pc));
            selected.append(hex(pc)).append('\t');
            if(f==null) selected.append("none\tnone\tNo containing function inferred; address may be code or data\n");
            else {
                selected.append(hex(f.getEntryPoint().getOffset())).append('\t').append(f.getName()).append("\tGhidra-inferred boundaries and prototype\n");
                unique.put(f.getEntryPoint().getOffset(),f);
            }
            ReferenceIterator ri=currentProgram.getReferenceManager().getReferencesTo(toAddr(pc));
            while(ri.hasNext()) {
                Reference ref=ri.next();
                Instruction ins=currentProgram.getListing().getInstructionAt(ref.getFromAddress());
                refs.append(hex(pc)).append('\t').append(hex(ref.getFromAddress().getOffset())).append('\t').append(ref.getReferenceType()).append('\t').append(ins==null?"":clean(ins.toString())).append('\n');
            }
        }
        write(out.resolve("selected_functions.tsv"),selected.toString());
        write(out.resolve("incoming_references.tsv"),refs.toString());
        DecompInterface iface=new DecompInterface();
        if(!iface.openProgram(currentProgram))throw new Exception("Native decompiler failed to open program");
        StringBuilder statuses=new StringBuilder("function_entry\tname\tcompleted\terror\n");
        try {
            for(Function f:unique.values()) {
                monitor.checkCancelled();
                DecompileResults dr=iface.decompileFunction(f,20,monitor);
                statuses.append(hex(f.getEntryPoint().getOffset())).append('\t').append(f.getName()).append('\t').append(dr.decompileCompleted()).append('\t').append(clean(dr.getErrorMessage())).append('\n');
                if(dr.decompileCompleted()&&dr.getDecompiledFunction()!=null)
                    write(out.resolve(String.format("function_%06x.c",f.getEntryPoint().getOffset())),"/* Ghidra pseudocode; boundaries, types and calling convention inferred. Not original source. */\n"+dr.getDecompiledFunction().getC());
            }
        } finally {iface.dispose();}
        write(out.resolve("decompilation.tsv"),statuses.toString());
        println("R06_PHASE_EXPORT_COMPLETE ranges="+ranges.length+" functions="+unique.size());
    }
}
