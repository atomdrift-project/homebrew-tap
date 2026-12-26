class Scan < Formula
  desc "Context-free malware detection using ML and cleave static analysis"
  homepage "https://github.com/atomdrift-project/scan"
  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/scan.git", branch: "main"

    depends_on "rust" => :build
  end

  # cleave is linked into atomscan as a library crate, so the cleave CLI is not
  # required -- but the analyzers it embeds still shell out to these tools.
  depends_on "rizin" => :recommended
  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.4.2/atomscan-3.4.2-aarch64-apple-darwin.tar.gz"
      sha256 "ed224de75542b4e3add6dd6f38a615d8ec4b18e321e9a3fbb05ceee4cca8ef4c"
    end
    on_intel do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.4.2/atomscan-3.4.2-x86_64-apple-darwin.tar.gz"
      sha256 "7e53cc07340ed9304a1fb262af5a386080bfb2cd49ca4293c9a14c3d7ff8d2d2"
    end
  end

  # musl, not gnu. The gnu builds are dynamically linked against libc.so.6,
  # libstdc++.so.6, and libgcc_s.so.1, and require symbols up to GLIBC_2.34 --
  # fine on a Homebrew tier 1 host (glibc >= 2.39), broken on RHEL 8 (2.28),
  # Debian 11 and Ubuntu 20.04 (2.31). Homebrew installs its own glibc and gcc
  # on those tier 2 systems, but that is for formulas it builds; a prebuilt
  # binary dropped into the Cellar is still resolved against the host's loader.
  # The musl builds are static-pie with zero NEEDED entries on both
  # architectures, so they have no version floor at all. isomer-action already
  # installs these same musl targets on Linux runners.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.4.2/atomscan-3.4.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b49421c64023a8d97ee196a719d5856793496aa3f82715c184663ec43cef723c"
    end
    on_intel do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.4.2/atomscan-3.4.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6f4572f882aa427564c837f25a21f7cf2902a29022a46c386a426e7a138db49f"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "atomscan"
    end
  end

  test do
    assert_match "atomscan", shell_output("#{bin}/atomscan --help")
    assert_match version.to_s, shell_output("#{bin}/atomscan --version")

    # Scan a real file rather than stopping at --help. yara-x compiles rules to
    # WebAssembly and runs them through wasmtime/cranelift, so this is the first
    # thing to touch the JIT -- and on macOS a hardened-runtime build with
    # insufficient entitlements is SIGKILLed here ("Code Signature Invalid")
    # while --help and --version still pass. Keep this test executing a scan.
    (testpath/"sample.sh").write <<~EOS
      #!/bin/sh
      echo hello
    EOS
    assert_match "1 files scanned", shell_output("#{bin}/atomscan --no-update sample.sh 2>&1")
  end
end
