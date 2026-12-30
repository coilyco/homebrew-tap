class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1179.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aos-darwin-arm64"
    sha256 "c4cf591b59c863c104d80fc2fffc9f3dfa3c6586bec8a678c703974911b680b6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aoscompose-darwin-arm64"
      sha256 "c4cf591b59c863c104d80fc2fffc9f3dfa3c6586bec8a678c703974911b680b6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aosguard-darwin-arm64"
      sha256 "8670b26783db775523bde1279aa3d7daa758618e8255a2528b9195b59e857a4d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "426224c04a75f0b4272d5f015ebab6f1d61968e1c0147d31eb64a94a76ed4dee"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aos-linux-amd64"
      sha256 "188f85151c0cdbef754a747ed6a3b245f169cb2483d2a63a3114df8b4382a257"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aoscompose-linux-amd64"
        sha256 "188f85151c0cdbef754a747ed6a3b245f169cb2483d2a63a3114df8b4382a257"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aosguard-linux-amd64"
        sha256 "5fc3b10ec472f9faba541fe77a099439b705f84f1a166651d05354ffdae2e749"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/treehouse-linux-amd64"
        sha256 "982fbf55d5b60ff0268d68c092803aa8fab2a1dc7190d2b9f02bc7a1c1065c3d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aos-linux-arm64"
      sha256 "01314374440303c7fadc8eeba2d07185de2bad8c3da768e98f452e0fd6c3b597"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aoscompose-linux-arm64"
        sha256 "01314374440303c7fadc8eeba2d07185de2bad8c3da768e98f452e0fd6c3b597"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/aosguard-linux-arm64"
        sha256 "de7596188ab84b9dc5a7d961396793b2016d1e5dfaffba10897ef8083ef74495"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1179.0/treehouse-linux-arm64"
        sha256 "9f18cc1cbca979abacf3f82fa7696e84bbc462438ee4cc6e649aea5543e750b8"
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
