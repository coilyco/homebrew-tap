class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.683.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aos-darwin-arm64"
    sha256 "622538ad2cb57d82265678377a79f7f09e65fda253d72a776d01a9fdcd188c5c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aoscompose-darwin-arm64"
      sha256 "622538ad2cb57d82265678377a79f7f09e65fda253d72a776d01a9fdcd188c5c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aosguard-darwin-arm64"
      sha256 "58bf7b7fb9e4aaf027e4dcec586a78b876290befe5ddd9bef76f7dded1bb34e7"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "87cb9016e932e75d3dd3c59783cf7e4d7669fcfbe133f1102baaa23226303cff"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aos-linux-amd64"
      sha256 "fbed52912041dd64ff0da7e8f6a805bf274d439fedadd80736e6ef882e81a1c6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aoscompose-linux-amd64"
        sha256 "fbed52912041dd64ff0da7e8f6a805bf274d439fedadd80736e6ef882e81a1c6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aosguard-linux-amd64"
        sha256 "821c3eff8130b270e1bf06cc0d741cd349d62dd81f71f51e0bda91236313ca95"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aterm-linux-amd64"
        sha256 "804cbb2cdc40b36739ac7b008417b11812aee3f0a9d34840aeef5e4fc0540b8e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aos-linux-arm64"
      sha256 "ff999a5b316813c797a971a982a5d14306b8267b7bc7e568ca642af843efcca2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aoscompose-linux-arm64"
        sha256 "ff999a5b316813c797a971a982a5d14306b8267b7bc7e568ca642af843efcca2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aosguard-linux-arm64"
        sha256 "0ba033818f2b850501160bbc9d5daf0e68ce2cfdbf2caf084db4abb967f57741"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.683.0/aterm-linux-arm64"
        sha256 "f7e4004094dcb3be9c9dd4b832df56b251943f9c1dad3408b27ef5838f3b959c"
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
