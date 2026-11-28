class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.678.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aos-darwin-arm64"
    sha256 "f81b7a65126b5dc8ede6773815922a6c3c6b31c7df46263d229db60c63b88359"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aoscompose-darwin-arm64"
      sha256 "f81b7a65126b5dc8ede6773815922a6c3c6b31c7df46263d229db60c63b88359"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aosguard-darwin-arm64"
      sha256 "0aa37096b743d2ccfba63e37d74ee48378754b0fed8674fb6adf7e8904650c29"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "09b8d387b75a2eeb5f49a839146015197231be05dc0fd7f7518a94e18f560d96"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aos-linux-amd64"
      sha256 "6977e166f727ac031f68cb9963b0a79c743c6e421e39601aead38fd189352cbf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aoscompose-linux-amd64"
        sha256 "6977e166f727ac031f68cb9963b0a79c743c6e421e39601aead38fd189352cbf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aosguard-linux-amd64"
        sha256 "99a6c1c7aa52b7df8b9d34a5b3e053f12323212acdb3768e9023b049d357d661"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aterm-linux-amd64"
        sha256 "e269cf9e4ded5d7222cd46736a4444241400de29ebcd68301d5f7be51df6fa60"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aos-linux-arm64"
      sha256 "50f926e6af13603e4ec66a6612fbf1f4f3db221d1df5553c8bf6c4ff8f9bacbe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aoscompose-linux-arm64"
        sha256 "50f926e6af13603e4ec66a6612fbf1f4f3db221d1df5553c8bf6c4ff8f9bacbe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aosguard-linux-arm64"
        sha256 "17c7972b29cbc6cbe8924a34344c39f19e61bf4837e6d956af7b875d52382535"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.678.0/aterm-linux-arm64"
        sha256 "ec26d2d9a15a54e80a754d8e9f969876ac266091385f6601ddb075809f9aa1bc"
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
