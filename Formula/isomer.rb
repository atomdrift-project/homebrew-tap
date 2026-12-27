class Isomer < Formula
  desc "Supply-chain attack detection at a molecular level"
  homepage "https://github.com/atomdrift-project/isomer"

  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/isomer.git", branch: "main"

    depends_on "rust" => :build
  end

  # isomer links cleave as a library, so the cleave CLI is not required -- but
  # the analyzers it embeds still shell out to these tools.
  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/isomer/releases/download/v0.6.0/isomer-0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "d4908abc6b4d8ad632856e28c9b636c7606dfffc1835f5cf99e3179a7744702b"
    end
    on_intel do
      url "https://github.com/atomdrift-project/isomer/releases/download/v0.6.0/isomer-0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "b202b3b4acf532d79dea3576758dcef3b0c2a121433db7f75dc6e023b1d14c05"
    end
  end

  # Static musl binaries avoid host glibc and libstdc++ requirements.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/isomer/releases/download/v0.6.0/isomer-0.6.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "0ba7feadef7eb6afe450359f7cae487cada9e5edad6484933c0d63e1b6e3e07f"
    end
    on_intel do
      url "https://github.com/atomdrift-project/isomer/releases/download/v0.6.0/isomer-0.6.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "9a60fd5322ebdcc2e2b80ee799a6aa6fedfbd7ad9a0810c04c5f29cb68b72431"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "isomer"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/isomer --version")
  end
end
