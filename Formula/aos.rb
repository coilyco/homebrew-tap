class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.666.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aos-darwin-arm64"
    sha256 "a8b54ca40d6e268f828fc7ffe5f848b1c9e519b6c892ed21fb7e45a8dec0d6cf"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aoscompose-darwin-arm64"
      sha256 "a8b54ca40d6e268f828fc7ffe5f848b1c9e519b6c892ed21fb7e45a8dec0d6cf"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aosguard-darwin-arm64"
      sha256 "46bae08f1e37b19d8b974a87f9779adaab5dc8ae6aeb0abbb02766b68f1cdccd"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8f2a23d058716211581b1a4c6547a410f7ab87b93629092c8c62565e3d8a0c56"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aos-linux-amd64"
      sha256 "85af9837382996feaa5b0419f89d83bdd76354bad7e0342906de27c1de8be954"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aoscompose-linux-amd64"
        sha256 "85af9837382996feaa5b0419f89d83bdd76354bad7e0342906de27c1de8be954"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aosguard-linux-amd64"
        sha256 "aeaaf8ca0f7c395ad6304fb9f281dd24a80c0b695bd6f000b9375f25a6e8499c"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aterm-linux-amd64"
        sha256 "d4a0a571baab7c75e6e739ea3f19fd9d01e37ca14a702fc5f11a4e69cf26c811"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aos-linux-arm64"
      sha256 "1fd240a7efaee7a2dde980196d720dcdaeb02c65cc23a6a242430effe13ce09d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aoscompose-linux-arm64"
        sha256 "1fd240a7efaee7a2dde980196d720dcdaeb02c65cc23a6a242430effe13ce09d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aosguard-linux-arm64"
        sha256 "b79efe9e85fb2559cb98e3f3b873b460b29c95fc645ac70cebe1fb4c78c92828"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.666.0/aterm-linux-arm64"
        sha256 "d5258e00aa8f194723b1820a4425580e1826ec7e5bd34af8dcf1406202b3719c"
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
