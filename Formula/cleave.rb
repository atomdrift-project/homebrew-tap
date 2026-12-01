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
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0-rc.1/cleave-3.3.0-rc.1-aarch64-apple-darwin.tar.gz"
      sha256 "52cbd142998022e08a5e7eed6f8096d87ffec5817af0b312f60defee61944f68"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0-rc.1/cleave-3.3.0-rc.1-x86_64-apple-darwin.tar.gz"
      sha256 "7e1f900f739780869982355699c3dc925899df1f1364184bbb3e332d098a95ff"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0-rc.1/cleave-3.3.0-rc.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "d8f5eb1f9a3a93ccd64e864b7ea8f0896d1c1664487d90424b93e79c0b3fd7c6"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.3.0-rc.1/cleave-3.3.0-rc.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "db788b8b44995b8818bdffa121f48105d97325651658a6a1271ac0f9ee998352"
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
