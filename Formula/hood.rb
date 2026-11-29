class Hood < Formula
  desc "Scan HTTP(S) payloads before they reach package managers and installers"
  homepage "https://github.com/atomdrift-project/hood"

  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/hood.git", branch: "main"

    depends_on "rust" => :build
  end

  # hood links atomdrift-scan as a library, so the atomscan CLI is not required
  # -- but the analyzers it embeds still shell out to these tools.
  depends_on "rizin" => :recommended
  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/hood/releases/download/v0.3.0/hood-0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "4a82e12b707a6f52fed0c02d6a6138961648607dcd79b6fde6d982a170bd533e"
    end
    on_intel do
      url "https://github.com/atomdrift-project/hood/releases/download/v0.3.0/hood-0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "50f9ee4596a1d171ecbad57e3458a401118bdc506dc64453ed06f72529a6e14c"
    end
  end

  # Static musl binaries avoid host glibc and libstdc++ requirements.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/hood/releases/download/v0.3.0/hood-0.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "147f7e6ad3ad3adf803f1038f8f4e3561dd7e68b1642cd0d6949ef1c7f3559fe"
    end
    on_intel do
      url "https://github.com/atomdrift-project/hood/releases/download/v0.3.0/hood-0.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "9d4ae6f595f64e39745209be5c391da7ad4c8abcb5db4bbc3ffc00de43aa355c"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "hood"
    end
  end

  test do
    assert_match "hood", shell_output("#{bin}/hood --help")
  end
end
