package com.tns;
import android.content.*; import android.os.*; import java.lang.reflect.*; import java.util.*;
/** The real service object with stand-ins for whatever could touch the phone: no settings, no microphone. */
public class BenchService {
  static BroadcastReceiver key; static Context ctx; static final Map<String, Object> kept = new HashMap<>();
  static Object prefs(final Class<?> what) { return Proxy.newProxyInstance(what.getClassLoader(), new Class<?>[] {what}, new InvocationHandler() {
    public Object invoke(Object self, Method m, Object[] a) { String n = m.getName();
      if (n.equals("edit")) return prefs(SharedPreferences.Editor.class);
      if (n.startsWith("put")) { kept.put((String) a[0], a[1]); return self; }
      if (n.startsWith("get")) return kept.containsKey(a[0]) ? kept.get(a[0]) : a[1];
      return null; } }); }
  static class Safe extends ContextWrapper { Safe(Context c) { super(c); }
    @Override public SharedPreferences getSharedPreferences(String n, int m) { return (SharedPreferences) prefs(SharedPreferences.class); }
    @Override public ContentResolver getContentResolver() { throw new IllegalStateException("no settings in a test"); }
    @Override public Intent registerReceiver(BroadcastReceiver r, IntentFilter f, int x) { key = r; System.out.println("receiver for " + f.getAction(0) + ", " + f.getAction(1)); return null; }
    @Override public void unregisterReceiver(BroadcastReceiver r) { key = null; System.out.println("receiver gone"); }
    @Override public Object getSystemService(String n) { System.out.println("asked for " + n); throw new IllegalStateException("no " + n + " in a test"); } }
  static void press(final Handler h, long at, final String what) { h.postDelayed(new Runnable() { public void run() { key.onReceive(ctx, new Intent(what)); } }, at); }
  public static void main(String[] a) throws Exception {
    System.setProperty("bench.apk", a[0]); System.setProperty("bench.runs", "1"); System.setProperty("bench.files", "service");
    Looper.prepareMainLooper(); new com.tns.gen.java.lang.Runnable_Bench().run(); System.setProperty("bench.files", a[1]);
    new Thread(new com.tns.gen.java.lang.Runnable_Feeder(), "feeder").start();
    Object at = Class.forName("android.app.ActivityThread").getMethod("systemMain").invoke(null);
    Context sys = (Context) at.getClass().getMethod("getSystemContext").invoke(at);
    final Object s = Class.forName("me.vinspee.redbutton.PttService").getConstructor().newInstance();
    Method m = ContextWrapper.class.getDeclaredMethod("attachBaseContext", Context.class); m.setAccessible(true); ctx = new Safe(sys); m.invoke(s, ctx);
    final Method on = s.getClass().getSuperclass().getDeclaredMethod("onServiceConnected"); on.setAccessible(true); on.invoke(s);
    Handler h = new Handler(Looper.getMainLooper()); String D = "android.intent.action.PTT.down", U = "android.intent.action.PTT.up";
    press(h, 300, D); press(h, 500, D); press(h, 2500, U);   // a sentence; the key repeats
    press(h, 3200, D); press(h, 3205, U);                    // a slip of the finger
    press(h, 3600, D); press(h, 5700, U); press(h, 5760, D); press(h, 7800, U); // two, one right after the other
    h.postDelayed(new Runnable() { public void run() { try { Method u = s.getClass().getMethod("onUnbind", Intent.class); System.out.println("unbind " + u.invoke(s, (Object) null)); on.invoke(s); } catch (Exception e) { e.printStackTrace(); } } }, 8600);
    press(h, 8800, D); press(h, 10900, U);
    h.postDelayed(new Runnable() { public void run() { System.out.println("kept " + kept); System.exit(0); } }, 15500);
    Looper.loop(); } }
