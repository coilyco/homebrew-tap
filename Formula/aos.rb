class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1034.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aos-darwin-arm64"
    sha256 "22b00473e42d8d20bbaa523f67b71927ffb0b8a762d53d275ae0e21361042f37"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aoscompose-darwin-arm64"
      sha256 "22b00473e42d8d20bbaa523f67b71927ffb0b8a762d53d275ae0e21361042f37"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aosguard-darwin-arm64"
      sha256 "945ad1599ad687059d010fa8642d58480a786dd8f352bdde6f6671e6af445878"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a264a9b997e1c7a146095fd8e6f86cdaf4b2cf5fd1a0e8a17e98c6e085d44a33"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aos-linux-amd64"
      sha256 "d65593941c874297aef755935283f580f3e73eb016462f56975c832c976c941f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aoscompose-linux-amd64"
        sha256 "d65593941c874297aef755935283f580f3e73eb016462f56975c832c976c941f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aosguard-linux-amd64"
        sha256 "1a68e47d98a5b447852d6ef33db69cb1c8571a9a0de2b65b18e66de9046e0e93"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/treehouse-linux-amd64"
        sha256 "696f19b9c93b04322dc279241e80a002d1037092e679dd4dc5d8779fd23e5e32"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aos-linux-arm64"
      sha256 "15fd4e55c9005cca6a7d733708c0042e4def7c6e1b4a2ad214992b3e35ffd56d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aoscompose-linux-arm64"
        sha256 "15fd4e55c9005cca6a7d733708c0042e4def7c6e1b4a2ad214992b3e35ffd56d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/aosguard-linux-arm64"
        sha256 "ea82dac3f327e9ded8f224613c0652867cb4acfc860fa2436ac337ece5f12da1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1034.0/treehouse-linux-arm64"
        sha256 "e769aa8974d0b2e5718c6c603486ebb8925a2c9b3bfec509b131b622683f1639"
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
