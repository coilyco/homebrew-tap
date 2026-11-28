class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.270.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.270.0/umbra-darwin-amd64"
      sha256 "bb1c43e81b0d39fcf54200c362996535e87d9d723b41359e8f80b2e2fc5e799e"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.270.0/umbra-darwin-arm64"
      sha256 "7208591ff0bccb1535f6ad66dd16f3f7e124f662ef0b790afdb2e45fc7ebab33"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.270.0/umbra-linux-amd64"
      sha256 "cd64130c7c190e03d918a324a9879fd560e0691a5c962337f967bb863d2dec97"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.270.0/umbra-linux-arm64"
      sha256 "ffae28e8db8b020259593091d894dac9b6441fe1c28641827b0e9e08f54e4ef6"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
