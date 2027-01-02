class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1202.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aos-darwin-arm64"
    sha256 "6934765b004f9c15675437f32668c5b4edf4ec28fc3037e55e495569a3e032eb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aoscompose-darwin-arm64"
      sha256 "6934765b004f9c15675437f32668c5b4edf4ec28fc3037e55e495569a3e032eb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aosguard-darwin-arm64"
      sha256 "2d87f24c30736df0d04d21c02fd6042bdc8a6776bf4c410a5f329fa4555c7dcc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a48cd36de26a281a77d0c5dce1439a3724f98c2cf43b9d3ee831576bad20206e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aos-linux-amd64"
      sha256 "0d8fe034f2c1a7da7de6bbfcb86aab39c892d11f81d9688076600821bc8e331a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aoscompose-linux-amd64"
        sha256 "0d8fe034f2c1a7da7de6bbfcb86aab39c892d11f81d9688076600821bc8e331a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aosguard-linux-amd64"
        sha256 "c797329d6de07dc9ff43d7a3d93ddf8b2852b0697d39b693ca75d05782133597"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/treehouse-linux-amd64"
        sha256 "d8100d64d6bd4fa1eb4945e9ae1b5e54d7abc941ffeeec1ba73a6610b399ba6c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aos-linux-arm64"
      sha256 "6c53e148f7acda5ed9a972dea0fc210e823699fa89d5e209e098459d052d5315"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aoscompose-linux-arm64"
        sha256 "6c53e148f7acda5ed9a972dea0fc210e823699fa89d5e209e098459d052d5315"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/aosguard-linux-arm64"
        sha256 "530dba2b5b5b675e83093c663b4adc8cd600e76fe8d67d85681a7d1ad9b9af49"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1202.0/treehouse-linux-arm64"
        sha256 "e3d6efb9dd6a947961e9c55eaefaaec1777049902ba5418f37005fc5c98df106"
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
