class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.273.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.273.0/umbra-darwin-amd64"
      sha256 "4d37aa73760cbb82a2d54344b935a8bed63422c6b56e1be2cb0bc3d4f52ab2bf"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.273.0/umbra-darwin-arm64"
      sha256 "6903e5abf6ed2f2107798cfa4fea0fea924f7e58ed4c769cb1763b5ce9520954"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.273.0/umbra-linux-amd64"
      sha256 "f610c56db92054321c505b9e337097c345da21833d5c18038611052512306938"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.273.0/umbra-linux-arm64"
      sha256 "f8db525dcaf1095afc0f2b25500d01a22ed50261ab9f7d6518be252a223cc52b"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
