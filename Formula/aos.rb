class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.996.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aos-darwin-arm64"
    sha256 "b247c10ef55faf8bf087ebeadec39e745bc0378bce23e248c1b4cd51bf3e0225"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aoscompose-darwin-arm64"
      sha256 "b247c10ef55faf8bf087ebeadec39e745bc0378bce23e248c1b4cd51bf3e0225"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aosguard-darwin-arm64"
      sha256 "131ed67dd1c0d981c2f2b4162af7574fb57c7740bcf0acd61efd9deb0031df3a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9e49764f7e4971d10e98c6fb064ff227fe6fd0a5f6538b6a1e0ee0e074308049"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aos-linux-amd64"
      sha256 "af975b10b835dd0d28a8f29cb0a90d97e361753bbfd88235f842d9b22a4d0404"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aoscompose-linux-amd64"
        sha256 "af975b10b835dd0d28a8f29cb0a90d97e361753bbfd88235f842d9b22a4d0404"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aosguard-linux-amd64"
        sha256 "3d2acafbd809b2da70e26d99fd99839d0500dfc497798d1546947db1f80e2518"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/treehouse-linux-amd64"
        sha256 "733fc1180ae890a1b378abbe51d407a6fdf98ab4b9ac68678d5fc2e868ab162a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aos-linux-arm64"
      sha256 "e70e37cfb813ceba82f458e30faf9df0f3a7ea51db597f2658c9f54e9c49f6d3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aoscompose-linux-arm64"
        sha256 "e70e37cfb813ceba82f458e30faf9df0f3a7ea51db597f2658c9f54e9c49f6d3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/aosguard-linux-arm64"
        sha256 "b1117164e2b43d2130282b9177dcb4de4d8e6ba2485fb9b91f13bd260c9ddf9e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.996.0/treehouse-linux-arm64"
        sha256 "5bd2db84dfb50085bcb1341c5561a497f31c23561338d8a37e53e8444954b780"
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
