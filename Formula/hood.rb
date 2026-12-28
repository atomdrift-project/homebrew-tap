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
      url "https://github.com/atomdrift-project/hood/releases/download/v1.3.0/hood-1.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "271d21f662f14a89e940ce2d0b1e2dd1966c697254c4035738decd6876553767"
    end
    on_intel do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.3.0/hood-1.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "280596c15430ec800250abfb910d28f499553001cfa7c81f563a712f0c987a5f"
    end
  end

  # Static musl binaries avoid host glibc and libstdc++ requirements.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.3.0/hood-1.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c8cdd687a9f03655004790688621b2ff7ba16098b0301c823119be6cb5db6b5f"
    end
    on_intel do
      url "https://github.com/atomdrift-project/hood/releases/download/v1.3.0/hood-1.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "58b7d9baacada59a650ff17b2589e86de5cf5684b2073e6de86a4df0fbc153cf"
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
