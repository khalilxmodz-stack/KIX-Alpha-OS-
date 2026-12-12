package org.kix;

/**
 * Small Java 8 bytecode test used to verify the embedded JVM and JNI bridge.
 */
public final class KixNativeProbe {
    static {
        System.loadLibrary("kixjni");
    }

    private KixNativeProbe() {
    }

    public static native String getNativeInfo();

    public static void main(String[] args) {
        System.out.println("KIX Java runtime: " + System.getProperty("java.version"));
        System.out.println("KIX Java architecture: " + System.getProperty("os.arch"));
        System.out.println(getNativeInfo());
    }
}
