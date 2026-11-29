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
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.2.0/cleave-3.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "f13cc458d121fd60910de4d6d56513f29044f0e76bb9be20f841b8487f61671b"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.2.0/cleave-3.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "7cd43aea8352d0a913ad2e41702a808eb195eb0df07dbdac4d131218f7e2959d"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.2.0/cleave-3.2.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8fb3a503cff7704832eeae17b619a8cdfc3e4cc924171a12b8be3bd4328b0d5f"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.2.0/cleave-3.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "264156ee97da785ddaa412f886729f24efb1cb1c5ad4792b04688b1b3bd0f2e6"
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
