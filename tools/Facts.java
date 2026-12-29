// nsClassFacts.tsv, as android-host/gradle/ns-metadata.gradle writes it (no Compose, no API levels).
import org.objectweb.asm.*; import java.io.*; import java.util.*; import java.util.zip.*;
public class Facts { public static void main(String[] a) throws Exception {
 try (ZipFile z = new ZipFile(a[0]); Writer w = new OutputStreamWriter(new FileOutputStream(a[1]), "UTF-8")) {
  List<ZipEntry> es = new ArrayList<>(); z.stream().filter(e -> e.getName().endsWith(".class") && !e.getName().startsWith("META-INF/")).forEach(es::add);
  es.sort(Comparator.comparing(ZipEntry::getName));
  for (ZipEntry e : es) { ClassReader r = new ClassReader(z.getInputStream(e).readAllBytes());
   w.write("C\t" + r.getClassName() + "\t" + r.getAccess() + "\t" + String.join(",", r.getInterfaces()) + "\n");
   r.accept(new ClassVisitor(Opcodes.ASM9) { public MethodVisitor visitMethod(int acc, String n, String d, String s, String[] x) {
     if ((acc & (Opcodes.ACC_PRIVATE | Opcodes.ACC_SYNTHETIC)) == 0 && ((acc & (Opcodes.ACC_ABSTRACT | Opcodes.ACC_FINAL)) != 0 || (acc & Opcodes.ACC_PUBLIC) == 0)) try { w.write("M\t" + n + d + "\t" + acc + "\n"); } catch (IOException i) { throw new RuntimeException(i); }
     return null; } }, 7); } } } }
