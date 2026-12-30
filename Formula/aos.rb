class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1186.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aos-darwin-arm64"
    sha256 "b7a968614926f8e801f7f030dd46d0db4f19d0744fe3089402b836ac552f2018"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aoscompose-darwin-arm64"
      sha256 "b7a968614926f8e801f7f030dd46d0db4f19d0744fe3089402b836ac552f2018"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aosguard-darwin-arm64"
      sha256 "390caa602e1196bd6007f86eda9760cccba2ef8c7bb1bae235f5c646c5ae10fb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8097ad816dbfccdde8c7d348931ec7b4bc761849e7424faa6caa6a134fbe161b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aos-linux-amd64"
      sha256 "26efaa609a401d1ec9b254f48c95a8f42919282f19f7f27fb9526471579bfbd6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aoscompose-linux-amd64"
        sha256 "26efaa609a401d1ec9b254f48c95a8f42919282f19f7f27fb9526471579bfbd6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aosguard-linux-amd64"
        sha256 "e2d28b2ac4acd059116d43d6c5d75fab8216eba373d220afde8042ae3cf8758d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/treehouse-linux-amd64"
        sha256 "dc5ae976d91c49eb6ed3beb0300d800024addc14bfbb6fe4bb67c17f6e7a12c5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aos-linux-arm64"
      sha256 "93a73f143e8f4b754e76e5d70aae6e061ee894a97882fe704b9fd372df0875e0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aoscompose-linux-arm64"
        sha256 "93a73f143e8f4b754e76e5d70aae6e061ee894a97882fe704b9fd372df0875e0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/aosguard-linux-arm64"
        sha256 "8e4f58133f7b3af480dd4aaf43572c3e5c20792df66afa339d7dabed658033d5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1186.0/treehouse-linux-arm64"
        sha256 "7b92669f43a3d2348a6b33c3f25ee153d3af80e680f57598ccc50dfd01f33b87"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
