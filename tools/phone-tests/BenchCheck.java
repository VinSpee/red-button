package com.tns;
import java.io.*; import java.lang.reflect.*; import java.util.*;
/** Do the methods and fields that the bindings name exist on this phone? Lines: M|S|F|G class name signature. */
public class BenchCheck { 
  static String d(Class<?> c) { return c == void.class ? "V" : java.lang.reflect.Array.newInstance(c, 0).getClass().getName().substring(1).replace('.', '/'); }
  static boolean has(Class<?> c, String n, String sig, boolean field) { if (c == null) return false;
    if (field) { for (Field f : c.getDeclaredFields()) if (f.getName().equals(n) && d(f.getType()).equals(sig)) return true; }
    else if (n.equals("<init>")) { for (Constructor<?> k : c.getDeclaredConstructors()) { StringBuilder b = new StringBuilder("("); for (Class<?> p : k.getParameterTypes()) b.append(d(p)); if (b.append(")V").toString().equals(sig)) return true; } return false; }
    else for (Method m : c.getDeclaredMethods()) { if (!m.getName().equals(n)) continue; StringBuilder b = new StringBuilder("("); for (Class<?> p : m.getParameterTypes()) b.append(d(p)); if (b.append(")").append(d(m.getReturnType())).toString().equals(sig)) return true; }
    if (has(c.getSuperclass(), n, sig, field)) return true; for (Class<?> i : c.getInterfaces()) if (has(i, n, sig, field)) return true; return c.isInterface() && has(Object.class, n, sig, field); }
  public static void main(String[] a) throws Exception { int ok = 0, bad = 0; BufferedReader r = new BufferedReader(new FileReader(a[0])); for (String l; (l = r.readLine()) != null;) { String[] p = l.split("\t"); boolean g; try { g = has(Class.forName(p[1].replace('/', '.'), false, BenchCheck.class.getClassLoader()), p[2], p[3], p[0].equals("F")); } catch (Throwable t) { g = false; }
      if (g) ok++; else { bad++; System.out.println("missing " + l); } } System.out.println(ok + " exist, " + bad + " missing"); } }
