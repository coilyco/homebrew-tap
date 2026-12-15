class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.924.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aos-darwin-arm64"
    sha256 "99ce0b2dc68888e239038aee5279936242030cf39abe671c35cec95f5794006d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aoscompose-darwin-arm64"
      sha256 "99ce0b2dc68888e239038aee5279936242030cf39abe671c35cec95f5794006d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aosguard-darwin-arm64"
      sha256 "1fea89d00ba03f571965f5e9791006afb16bdcbf164ccaf2be85c996f6de6694"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "559554618999be65059fac6770f85b51b686da9d7810b250cd089511fa639049"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aos-linux-amd64"
      sha256 "dee39ef0b000c9332201c0d0449849d32a25816ab8d6bc076da5055059bdae56"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aoscompose-linux-amd64"
        sha256 "dee39ef0b000c9332201c0d0449849d32a25816ab8d6bc076da5055059bdae56"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aosguard-linux-amd64"
        sha256 "d5d0c91b1a72b0df31b6b5d12d778105fcde193f765e2fe270ec39234931aa72"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/treehouse-linux-amd64"
        sha256 "881e05e73dced7bc505879a90ddd282925d73da1374fe02f04b2e3843c8d9d62"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aos-linux-arm64"
      sha256 "a917943014e8c9628d86ed4c4f1a1ed6e04bd8a2cd3911560d2e8851f0bc6416"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aoscompose-linux-arm64"
        sha256 "a917943014e8c9628d86ed4c4f1a1ed6e04bd8a2cd3911560d2e8851f0bc6416"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/aosguard-linux-arm64"
        sha256 "505460f6dc3402ccc88747bfe0813fee4275dff31ab017fd4385306d57f7ab4e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.924.0/treehouse-linux-arm64"
        sha256 "149342e06a88200f6f1cc14ea65dff9b79373267eb333b46ad7b9dba910b641e"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
