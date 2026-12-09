class Stng < Formula
  desc "Language-aware string extraction for Go and Rust binaries"
  homepage "https://github.com/atomdrift-project/stng"

  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/stng.git", branch: "main"

    depends_on "rust" => :build
  end

  # Optional disassembler integration enables deeper extraction and --xorscan.
  depends_on "rizin" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.1.0/stng-3.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "a9afe73aae0445742290dbbbb245d6bc32682c10064bb514b1216ba97c3f6b47"
    end
    on_intel do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.1.0/stng-3.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "efe2ddd15ea0155009d084654f47ff8615b6ccb0ccf61a1f7032b3b9855141bb"
    end
  end

  # Static musl binaries avoid host glibc and libstdc++ requirements.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.1.0/stng-3.1.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "cf4c5b5dc2a5c4d0c2afbcc0cbb2d320880b970035f299a0264c47d12f84320f"
    end
    on_intel do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.1.0/stng-3.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1096550a9481368fe461fe1c4f2336c715ebbb907f3b25a8e461e9a6a71526a1"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "stng"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stng --version")
  end
end
