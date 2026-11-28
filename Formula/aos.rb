class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.657.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aos-darwin-arm64"
    sha256 "7d76e306782e4784557e3f181082a8fd6062558e4fbd2e131f6ddc172063a0ca"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aoscompose-darwin-arm64"
      sha256 "7d76e306782e4784557e3f181082a8fd6062558e4fbd2e131f6ddc172063a0ca"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aosguard-darwin-arm64"
      sha256 "0fb4b34d108c30d587e83f4191dda09d19c1785a64a5d1047b80f5d60ec1c7e5"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d3361c597d71b202c15da543d0bc5fae7a79d48f8131f66c722330aa4281c50f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aos-linux-amd64"
      sha256 "e0777eae7b0624de863ed30e2611a30becc39df80a82ac551592aac61a4777f2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aoscompose-linux-amd64"
        sha256 "e0777eae7b0624de863ed30e2611a30becc39df80a82ac551592aac61a4777f2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aosguard-linux-amd64"
        sha256 "07eaf21455dc536247590fad671426bcc17fddd9155135f30f39eeee74abb452"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aterm-linux-amd64"
        sha256 "cfe8ed96d2913b98bce6ce874f576581172c56f55e6c1c96b9de48ed3a4a79ab"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aos-linux-arm64"
      sha256 "46bfc8c8e3de3881f7e0a9621f763b227feb2c44c7e07cc05f779b0e530e0f61"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aoscompose-linux-arm64"
        sha256 "46bfc8c8e3de3881f7e0a9621f763b227feb2c44c7e07cc05f779b0e530e0f61"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aosguard-linux-arm64"
        sha256 "5003f45765a4539bbb5273ee3b97f89d8a453a8882d19643406b51cedf590c80"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.657.0/aterm-linux-arm64"
        sha256 "8746a461a27f3dc572b224fa3e8c6e6f2420015f6ee86f762d4a5006c4a6a2f0"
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
