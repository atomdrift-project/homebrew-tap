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
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.4.0/cleave-3.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "dcabeacd5f7cec2157eee3610c25ae5fa4827dc96511ce6da8601e8ef066e0bb"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.4.0/cleave-3.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "03d1d2c0781e10be213d07336789279b89659bf53de3fe3032678bcf3bad4cb6"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.4.0/cleave-3.4.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "d914e229fd4eec3f9b9e7c4a695e27f0235c1ffe12d261f66b1b0707daeef332"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.4.0/cleave-3.4.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "37448ad5f64d0ab61a90e4c6fbcf956be4e1119bfdfe829dc4561995f90f0f64"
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
