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
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.7.0/cleave-3.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "c2679375d24eefb87914cfeefdb46f56c0183bb5ec190dff730cb25a177f91f8"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.7.0/cleave-3.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "6b0e8c27816d3d21498bb3564111ca4721027a6f73709a6217e199eb3c9c81b4"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.7.0/cleave-3.7.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "971020b9dfa59909a59ffa77fce59c10c836d484d84760b49704ff5b5d86ab20"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.7.0/cleave-3.7.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a36952f6d35675593fd5be92b421e5bcb383de57debc521aef28ba167942f707"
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
