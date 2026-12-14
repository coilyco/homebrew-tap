class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.280.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.280.0/umbra-darwin-amd64"
      sha256 "80f0ee5c7b16b5b7140bdd6d24730419e65bb62a1ba1c236524f6f34ca8de71b"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.280.0/umbra-darwin-arm64"
      sha256 "ac18dca59d09cb8d48f8f8df2fcfeca529b205d52c2020435a282c699c0c40b0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.280.0/umbra-linux-amd64"
      sha256 "3c0ebde058882638e04ea8696a0872a62c5c892ac81b3fcb1d03312d1ca7857d"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.280.0/umbra-linux-arm64"
      sha256 "4a5381aa51622b72994b7e799da1d3f6bd904c942398d10e4f0624da95b70a69"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
