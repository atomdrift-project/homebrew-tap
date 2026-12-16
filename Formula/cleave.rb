class Cleave < Formula
  desc "AST-aware software decomposition and deep static binary analysis"
  homepage "https://github.com/atomdrift-project/cleave"

  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/cleave.git", branch: "main"

    depends_on "rust" => :build
  end

  depends_on "rizin" => :recommended
  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0/cleave-3.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "17a8e21f45f5e2ee5ca3300a3ff596fab08d6b75eba2c02a9691b314643e3ca7"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0/cleave-3.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "575e7119317e0cf348be1c26f085c25ce9d63cd94b9cfa9f440a9e01e9f08ae9"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0/cleave-3.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "d07604d754d440279e2214cb94e40ec8165c8412f14b6db1fa46a342bd8d0373"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0/cleave-3.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "8733ae38169d8f64237ae61827ba8286a8d3c33b6912e1b313e0b63dc248947b"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "cleave"
    end
  end

  test do
    assert_match "cleave", shell_output("#{bin}/cleave --help")
    assert_match version.to_s, shell_output("#{bin}/cleave --version")
  end
end
