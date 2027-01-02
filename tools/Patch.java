// Adds post-API-23 signatures (all public SDK) to the compile-only API 23 jar.
import org.objectweb.asm.*; import java.util.*; import java.util.zip.*; import java.io.*;
public class Patch { static final int V=8;
 static byte[] in(ZipFile z,String n)throws Exception{return z.getInputStream(z.getEntry(n+".class")).readAllBytes();}
 static void out(String d,String n,byte[] b)throws Exception{File f=new File(d,n+".class");f.getParentFile().mkdirs();try(var o=new FileOutputStream(f)){o.write(b);}}
 interface A{void add(ClassVisitor v);}
 static void m(ClassVisitor v,int acc,String n,String d){MethodVisitor m=v.visitMethod(acc,n,d,null,null);if((acc&Opcodes.ACC_ABSTRACT)==0){m.visitCode();m.visitInsn(1);m.visitInsn(Opcodes.ATHROW);m.visitMaxs(1,9);}m.visitEnd();}
 static void c(ClassVisitor v,String n,Object x){v.visitField(25,n,x instanceof String?"Ljava/lang/String;":"I",null,x).visitEnd();}
 static void p(ZipFile z,String d,String n,A a)throws Exception{ClassWriter w=new ClassWriter(0);new ClassReader(in(z,n)).accept(new ClassVisitor(Opcodes.ASM9,w){public void visitEnd(){a.add(cv);super.visitEnd();}},0);out(d,n,w.toByteArray());}
 static void n(String d,String n,int acc,A a)throws Exception{ClassWriter w=new ClassWriter(0);w.visit(52,acc|32,n,null,"java/lang/Object",null);a.add(w);w.visitEnd();out(d,n,w.toByteArray());}
 public static void main(String[] a)throws Exception{ZipFile z=new ZipFile(a[0]);String d=a[1];
  String VE="android/os/VibrationEffect",AS="android/accessibilityservice/AccessibilityService",SK=AS+"$SoftKeyboardController";
  n(d,VE,1025,v->{m(v,9,"createOneShot","(JI)L"+VE+";");m(v,9,"createWaveform","([J[II)L"+VE+";");});
  p(z,d,"android/os/Vibrator",v->m(v,1,"vibrate","(L"+VE+";)V"));
  p(z,d,"android/content/Context",v->{c(v,"RECEIVER_EXPORTED",2);m(v,1025,"registerReceiver","(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;");});
  p(z,d,"android/content/ContextWrapper",v->m(v,1,"registerReceiver","(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;"));
  p(z,d,AS,v->{c(v,"SHOW_MODE_AUTO",0);c(v,"SHOW_MODE_HIDDEN",1);v.visitInnerClass(SK,AS,"SoftKeyboardController",25);m(v,17,"getSoftKeyboardController","()L"+SK+";");});
  n(d,SK,17,v->{v.visitInnerClass(SK,AS,"SoftKeyboardController",25);m(v,1,"setShowMode","(I)Z");});
  p(z,d,"android/speech/SpeechRecognizer",v->{c(v,"ERROR_TOO_MANY_REQUESTS",10);c(v,"ERROR_SERVER_DISCONNECTED",11);c(v,"ERROR_LANGUAGE_NOT_SUPPORTED",12);c(v,"ERROR_LANGUAGE_UNAVAILABLE",13);});
  p(z,d,"android/speech/RecognizerIntent",v->{c(v,"EXTRA_ENABLE_FORMATTING","android.speech.extra.ENABLE_FORMATTING");c(v,"FORMATTING_OPTIMIZE_QUALITY","quality");});
  String RI="android/speech/RecognizerIntent",SR="android/speech/SpeechRecognizer",IM="android/accessibilityservice/InputMethod",AC=IM+"$AccessibilityInputConnection";
  re(z,d,SR,v->{m(v,9,"isOnDeviceRecognitionAvailable","(Landroid/content/Context;)Z");m(v,9,"createOnDeviceSpeechRecognizer","(Landroid/content/Context;)L"+SR+";");m(v,1,"triggerModelDownload","(Landroid/content/Intent;)V");m(v,1,"checkRecognitionSupport","(Landroid/content/Intent;Ljava/util/concurrent/Executor;Landroid/speech/RecognitionSupportCallback;)V");});
  re(z,d,RI,v->{for(String x:new String[]{"","_CHANNEL_COUNT","_ENCODING","_SAMPLING_RATE"})c(v,"EXTRA_AUDIO_SOURCE"+x,"android.speech.extra.AUDIO_SOURCE"+x);});
  re(z,d,AS,v->{m(v,17,"getInputMethod","()L"+IM+";");m(v,1,"onCreateInputMethod","()L"+IM+";");});
  p(z,d,"android/view/View",v->{m(v,1,"setAccessibilityHeading","(Z)V");m(v,1,"setScreenReaderFocusable","(Z)V");m(v,1,"setFocusedByDefault","(Z)V");});
  p(z,d,"android/widget/TextView",v->{m(v,1,"getTextCursorDrawable","()Landroid/graphics/drawable/Drawable;");m(v,1,"setTextCursorDrawable","(Landroid/graphics/drawable/Drawable;)V");});
  p(z,d,"android/system/Os",v->m(v,9,"fcntlInt","(Ljava/io/FileDescriptor;II)I"));
  n(d,"android/speech/RecognitionSupport",17,v->{});
  n(d,"android/speech/RecognitionSupportCallback",1537,v->{m(v,1025,"onSupportResult","(Landroid/speech/RecognitionSupport;)V");m(v,1025,"onError","(I)V");});
  n(d,"android/view/inputmethod/TextAttribute",17,v->{});
  n(d,IM,1,v->{v.visitInnerClass(AC,IM,"AccessibilityInputConnection",17);m(v,1,"<init>","(L"+AS+";)V");m(v,1,"onStartInput","(Landroid/view/inputmethod/EditorInfo;Z)V");m(v,1,"onFinishInput","()V");m(v,1,"onUpdateSelection","(IIIIII)V");m(v,17,"getCurrentInputStarted","()Z");m(v,17,"getCurrentInputEditorInfo","()Landroid/view/inputmethod/EditorInfo;");m(v,17,"getCurrentInputConnection","()L"+AC+";");});
  n(d,AC,17,v->{v.visitInnerClass(AC,IM,"AccessibilityInputConnection",17);m(v,17,"commitText","(Ljava/lang/CharSequence;ILandroid/view/inputmethod/TextAttribute;)V");m(v,17,"setSelection","(II)V");});
 }
 static void re(ZipFile z,String d,String n,A a)throws Exception{ClassWriter w=new ClassWriter(0);new ClassReader(new FileInputStream(new File(d,n+".class"))).accept(new ClassVisitor(Opcodes.ASM9,w){public void visitEnd(){a.add(cv);super.visitEnd();}},0);out(d,n,w.toByteArray());}
}
