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
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.8.1/cleave-3.8.1-aarch64-apple-darwin.tar.gz"
      sha256 "e41cb1b8095103e362f9a551dba16715ecef23f9fad5b6b43fbcfab9333aa455"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.8.1/cleave-3.8.1-x86_64-apple-darwin.tar.gz"
      sha256 "736f01ddb76eddce05c955d13f15f58137dea621ba45a77bbd4655655a3f936f"
    end
  end

  # musl, not gnu -- see the note in scan.rb. The gnu builds carry a GLIBC_2.34
  # floor and a libstdc++ dependency; the musl ones are static with no floor.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.8.1/cleave-3.8.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "55f560610a3438b7384d9718e7ffa8386aca11be8eab0353999b5489b76fc495"
    end
    on_intel do
      url "https://github.com/atomdrift-project/cleave/releases/download/v3.8.1/cleave-3.8.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "371067500563ada143d2609471888cefd15f3513e1bd0f78f8b93942e1472965"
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
