class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.269.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.269.0/umbra-darwin-amd64"
      sha256 "ce5c75f460ae865b05d440acfed6f23756ef9eeea172dd90704d7a7ee7d3eac6"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.269.0/umbra-darwin-arm64"
      sha256 "628a2ef9551400f5ac49989836713f0da8593d21ddcb159bf3b5d893ceeff901"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.269.0/umbra-linux-amd64"
      sha256 "e209ef497ddde6350942cddce9b432900c3fec0415e3cba1e05515298e01521e"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.269.0/umbra-linux-arm64"
      sha256 "7c5de6c287e78b320d51f6b3bf11ba88b66dbeed127af6e4a956157134366533"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
