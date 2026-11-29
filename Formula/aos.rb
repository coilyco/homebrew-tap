class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.694.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aos-darwin-arm64"
    sha256 "6d1dc39f2e75f1e061d33602ac73566abb96300d7f3ad854a8fc4d733c35abd5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aoscompose-darwin-arm64"
      sha256 "6d1dc39f2e75f1e061d33602ac73566abb96300d7f3ad854a8fc4d733c35abd5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aosguard-darwin-arm64"
      sha256 "84e914d293d6b71048733ee0578c7c74e63542617d18c5d9cf4dd471bb17f4a5"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a55b0a121a4ee84fd803e676bbac03a939db64aaea75252c130c8c33a35502ee"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aos-linux-amd64"
      sha256 "aa82cc18e9f7f3168e51a942adfe2f71094bcc90f9feaca666b0d552915428b3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aoscompose-linux-amd64"
        sha256 "aa82cc18e9f7f3168e51a942adfe2f71094bcc90f9feaca666b0d552915428b3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aosguard-linux-amd64"
        sha256 "3c671ed92305f21c61eb1300aada50e6ff19c99f02f9064e0667f32ebf79b2a7"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aterm-linux-amd64"
        sha256 "7ec30487f2766a74dbb91f31a9743057d197070bc0287c2fb3ca79b95cadfe12"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aos-linux-arm64"
      sha256 "00da2ef0c20b0abc188d588e2e61b8fd6013e31f650213d1ff631b4abdad72d2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aoscompose-linux-arm64"
        sha256 "00da2ef0c20b0abc188d588e2e61b8fd6013e31f650213d1ff631b4abdad72d2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aosguard-linux-arm64"
        sha256 "1522d7da50288e9dc0c155e98298925bfe958edcd8a93cebd894f41ae4230d19"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.694.0/aterm-linux-arm64"
        sha256 "7c9a5c873235f5afff60c05970659020732b4ba73bf6a9e78d87f90a0d76d4be"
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
