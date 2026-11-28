class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.671.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aos-darwin-arm64"
    sha256 "45c099c12196c9e4c968d595a7e16d7b6f3ee7ce01b2d22ec443aae4c6bd34c6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aoscompose-darwin-arm64"
      sha256 "45c099c12196c9e4c968d595a7e16d7b6f3ee7ce01b2d22ec443aae4c6bd34c6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aosguard-darwin-arm64"
      sha256 "c9530bfb5237d69272bc59f063d515d64dac645cd7ab006e06c560ede7ab7c16"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6b79af910d0ff375a1d48ddd78f241441f61957dca01bdb54167cc4de35e6304"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aos-linux-amd64"
      sha256 "ea9030a13f582399b69c86f7864a86c23c3c3859af5d67b4a3dbebc3197a780a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aoscompose-linux-amd64"
        sha256 "ea9030a13f582399b69c86f7864a86c23c3c3859af5d67b4a3dbebc3197a780a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aosguard-linux-amd64"
        sha256 "a6d504567b6f4bafc4308aee7d809dcb2c70045e4c30c7fc090c441cb808fe8a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aterm-linux-amd64"
        sha256 "283bc3c7cf0a06424f45adb7b63969f18fac4bf0563b7b7fc59ce75aa0de9626"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aos-linux-arm64"
      sha256 "014f52df0c588b33c27d8152eda4d67a0289697a3a40fd8aeb2db8f0bc2a6880"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aoscompose-linux-arm64"
        sha256 "014f52df0c588b33c27d8152eda4d67a0289697a3a40fd8aeb2db8f0bc2a6880"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aosguard-linux-arm64"
        sha256 "5152ca4cbf7a390bc25d79a6e6e006c0640c6c2e9741fdc8f53399c5aaafbeec"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.671.0/aterm-linux-arm64"
        sha256 "6bae5387548a5d40d4df44ed4416a40c838df042a5d01050a7f6ac1d498cac8d"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
