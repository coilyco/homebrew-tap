class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.282.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.282.0/umbra-darwin-amd64"
      sha256 "fd6a2b6c0ecce87fc78d918ab1f053d34f2360b1575314c982b8dfe80db3c629"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.282.0/umbra-darwin-arm64"
      sha256 "c4b8dc239e6ba3d87f5d261cacb9964b20615f9c6bc489de74614ab3933e07c5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.282.0/umbra-linux-amd64"
      sha256 "a498771c88c7929e04f66d45c63505da3dfa0a3ec574fca20c005348bb605e90"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.282.0/umbra-linux-arm64"
      sha256 "9a0fa1cd1905e91196b63c5775318f4ecef63ad242055ef3a9f0e4c0e8b77950"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
