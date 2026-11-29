// Read-only export from the existing inferred ROM analysis; no ROM/RAM edits.
// @category CavemanNinja
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;

public class ExportStageListing extends GhidraScript {
    @Override protected void run() throws Exception {
        Path out = Paths.get(getScriptArgs()[0]);
        Files.createDirectories(out);
        StringBuilder listing = new StringBuilder("; Existing Ghidra 12.2 ROM analysis. Inferred instruction boundaries; no runtime mutation.\n");
        InstructionIterator instructions = currentProgram.getListing().getInstructions(true);
        while (instructions.hasNext()) {
            Instruction instruction = instructions.next();
            StringBuilder bytes = new StringBuilder();
            for (byte value : instruction.getBytes()) bytes.append(String.format("%02x", value & 255));
            listing.append(String.format("%06x  %-22s%s\n", instruction.getAddress().getOffset(), bytes, instruction));
        }
        Files.writeString(out.resolve("original_rom.asm"), listing.toString(), StandardCharsets.UTF_8);
        println("EXPORTED_STAGE_LISTING instructions=" + currentProgram.getListing().getNumInstructions());
    }
}
