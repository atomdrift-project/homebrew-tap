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
  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.5.0/hood-1.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "feba6042c528f8c4936dd096c8c437f8e1f223d5b772cfd1119b046f7ee451ae"
    end
    on_intel do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.5.0/hood-1.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "abc5789c41540dbf5f03827fd7083675c609db9351f8d34fa19ed5c9a5394384"
    end
  end

  # Static musl binaries avoid host glibc and libstdc++ requirements.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.5.0/hood-1.5.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b83e9b39fb0a850429b0a9f5409ca6952bf4c68f1bba1e25ce1c6a76d9e4973b"
    end
    on_intel do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.5.0/hood-1.5.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "56463c8c2652dfd4aad1c8272339567fcdbd46b924205cf9d4705a001449ee32"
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
