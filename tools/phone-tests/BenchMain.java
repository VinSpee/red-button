package com.tns;
public class BenchMain { public static void main(String[] a) throws Exception {
  boolean stream = a[0].equals("--stream"); if (stream) a = java.util.Arrays.copyOfRange(a, 1, a.length);
  System.setProperty("bench.stream", stream ? "1" : "0"); System.setProperty("bench.apk", a[0]); System.setProperty("bench.runs", a[1]);
  System.setProperty("bench.files", String.join(",", java.util.Arrays.copyOfRange(a, 2, a.length)));
  new com.tns.gen.java.lang.Runnable_Bench().run(); System.exit(0); } }
