class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.278.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.278.0/umbra-darwin-amd64"
      sha256 "0f6b9094db5c7d94199e77dbe520749b19182cbce9a7dfccb0d76dfd2ba836c6"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.278.0/umbra-darwin-arm64"
      sha256 "6422969bbb7c92ae1225cea8788e4e4da728a5de78b302aa8fc7cff70d61c87d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.278.0/umbra-linux-amd64"
      sha256 "ded89f32a1242c011a75f30acfedf53c3995108581f893203cefc6fcc785c65f"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.278.0/umbra-linux-arm64"
      sha256 "2fefb3c5c26f592a06c19e012bfffc706614ca0c40f8f3e7daaa1762fb2166dc"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
