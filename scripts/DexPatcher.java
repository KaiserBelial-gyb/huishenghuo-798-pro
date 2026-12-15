import brut.androlib.smali.SmaliBuilder;
import brut.androlib.smali.SmaliDecoder;
import com.android.tools.smali.dexlib2.Opcodes;
import com.android.tools.smali.dexlib2.dexbacked.DexBackedDexFile;
import com.android.tools.smali.dexlib2.writer.builder.DexBuilder;
import com.android.tools.smali.dexlib2.writer.io.FileDataStore;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public final class DexPatcher {
    public static void main(String[] args) throws Exception {
        String mode = args[0];
        if ("dis".equals(mode)) {
            File dummyZip = new File(args[1]);
            File dexFile = new File(args[2]);
            File outDir = new File(args[3]);
            outDir.mkdirs();
            byte[] bytes = Files.readAllBytes(dexFile.toPath());
            DexBackedDexFile dex = new DexBackedDexFile(bytes, 0);
            SmaliDecoder decoder = new SmaliDecoder(dummyZip, false);
            decoder.decodeFile(dex, outDir);
            System.out.println("Disassembled " + dexFile.getName() + " -> " + outDir);
        } else if ("asm".equals(mode)) {
            File smaliDir = new File(args[1]);
            File outDex = new File(args[2]);
            if (outDex.exists()) {
                outDex.delete();
            }
            DexBuilder dexBuilder = new DexBuilder(new Opcodes(24));
            SmaliBuilder smaliBuilder = new SmaliBuilder(24);
            List<Path> files;
            try (Stream<Path> walk = Files.walk(smaliDir.toPath())) {
                files = walk.filter(p -> p.toString().endsWith(".smali"))
                        .sorted()
                        .collect(Collectors.toList());
            }
            for (Path p : files) {
                if (!smaliBuilder.buildFile(p.toFile(), dexBuilder)) {
                    throw new RuntimeException("Smali build failed for: " + p);
                }
            }
            FileDataStore store = new FileDataStore(outDex);
            dexBuilder.writeTo(store);
            store.raf.close();
            System.out.println("Assembled " + files.size() + " smali files -> " + outDex + " (" + outDex.length() + " bytes)");
        } else {
            throw new IllegalArgumentException("Unknown mode: " + mode);
        }
    }
}
