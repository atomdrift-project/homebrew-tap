class Stng < Formula
  desc "Language-aware string extraction for Go and Rust binaries"
  homepage "https://github.com/atomdrift-project/stng"

  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/stng.git", branch: "main"

    depends_on "rust" => :build
  end

  # Optional disassembler integration enables deeper extraction and --xorscan.
  depends_on "rizin" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.2.1/stng-3.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "25c1ec2285a6d70c6115e584d6e477259d4f46ac9c609335f865075ea0b139c6"
    end
    on_intel do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.2.1/stng-3.2.1-x86_64-apple-darwin.tar.gz"
      sha256 "a8c191c9101639c665a74073448be777150704af2fc9af29bed06ca7b6f25761"
    end
  end

  # Static musl binaries avoid host glibc and libstdc++ requirements.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.2.1/stng-3.2.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "3c87559b49037a03dc4c8abdc90b707a1daea9dab03a0085ae6c1a8131c76c8a"
    end
    on_intel do
      url "https://github.com/atomdrift-project/stng/releases/download/v3.2.1/stng-3.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "cee455db5c14b4c898f204e6ff83cfb4b10cf8a357d1624c9e2a6f747f92db19"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "stng"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stng --version")
  end
end
