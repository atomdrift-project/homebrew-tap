class Cleave < Formula
  desc "AST-aware software decomposition and deep static binary analysis"
  homepage "https://github.com/atomdrift-project/cleave"

  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/cleave.git", branch: "main"

    depends_on "rust" => :build
  end

  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.9.1/cleave-3.9.1-aarch64-apple-darwin.tar.gz"
      sha256 "2a285d417d1b93c3cb099f4a0bb8e44f2a0486d696b6b2fae39bdcd117cc63ed"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.9.1/cleave-3.9.1-x86_64-apple-darwin.tar.gz"
      sha256 "5b71e9794e2760e65734170cbce885fea97c4936fe13ef63bc68e19dacca2f46"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.9.1/cleave-3.9.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9585a692490b4363aa066e6f13e16fd3c545a1a3a387b369d794e3ce8839181b"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.9.1/cleave-3.9.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "adfa39dde81277d5c2f8f89ed4cac54ad47146abd9c7de7910bc633d060e3c49"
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
