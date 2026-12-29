class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1159.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aos-darwin-arm64"
    sha256 "e29d2e1f9e9ad5ed90a011a5dcb8c3a22f07806a7c68198b6e9f88b1131cdcc2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aoscompose-darwin-arm64"
      sha256 "e29d2e1f9e9ad5ed90a011a5dcb8c3a22f07806a7c68198b6e9f88b1131cdcc2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aosguard-darwin-arm64"
      sha256 "04c0284d589661508e4fd1180d7c001afc7f412c8c8d0c76c72c09b8929a5e41"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cc82892ec12b2e8a4e3a09a5ba880275824abefa2641c46e9a8941cac0d18ecd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aos-linux-amd64"
      sha256 "b654250dcec3718ece97d9d8e8ecd819c33ddcd54439257fae001bee5ce6e094"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aoscompose-linux-amd64"
        sha256 "b654250dcec3718ece97d9d8e8ecd819c33ddcd54439257fae001bee5ce6e094"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aosguard-linux-amd64"
        sha256 "5358cae74df7a256dc9daf5af062987582c5af583594b4c4097a2b1bf62ae443"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/treehouse-linux-amd64"
        sha256 "3c20eef6170e21bcae2d9cf10461b6511e4de36ef6a82425e57951146effb842"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aos-linux-arm64"
      sha256 "a15cc45b1c60156ab1f58b730e4b73ac91fc772f5bfb154950068d3aa5fc3ad8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aoscompose-linux-arm64"
        sha256 "a15cc45b1c60156ab1f58b730e4b73ac91fc772f5bfb154950068d3aa5fc3ad8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/aosguard-linux-arm64"
        sha256 "7f2afba5a92129fbca72db01b28d03dc956adf5e16ea692fe575d26440c6666e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1159.0/treehouse-linux-arm64"
        sha256 "1a4a9346d3431216c06ead4ce9d59f0612291d7729741501d204187dd344168d"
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
