class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.975.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aos-darwin-arm64"
    sha256 "2793b48e333bbf62d390af4601350e559a56a4ff01dbd2767438d6d04237b276"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aoscompose-darwin-arm64"
      sha256 "2793b48e333bbf62d390af4601350e559a56a4ff01dbd2767438d6d04237b276"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aosguard-darwin-arm64"
      sha256 "f94af5ac78e9056bd63df3abd6929a1bb73ff9e0db3982d5826b81b0acadd53f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "431d7f94ab666c8f4a8337f77cf670a5e60b1fcdaa23ba63a79114bb1b3e8266"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aos-linux-amd64"
      sha256 "002f1760927d357e78c77e24bee7c7fbabcb83840ea209813e572a567f4d96a1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aoscompose-linux-amd64"
        sha256 "002f1760927d357e78c77e24bee7c7fbabcb83840ea209813e572a567f4d96a1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aosguard-linux-amd64"
        sha256 "930de2ea642d23ac8c5a66aab6554e1e52bde0b0d89157b8daee4a15cfb0d800"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/treehouse-linux-amd64"
        sha256 "f8000b746edffcfa633c1f4b48e63ba161089ad0992d772c4b32704e89fc9afa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aos-linux-arm64"
      sha256 "2d2c1852204efd975acbf75693e406073d7bb73221cdf9f3bbe1298ad543e505"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aoscompose-linux-arm64"
        sha256 "2d2c1852204efd975acbf75693e406073d7bb73221cdf9f3bbe1298ad543e505"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/aosguard-linux-arm64"
        sha256 "9614f4c198c2b9e15cb3892fff652704b2f92437dc4c38d698e8fa8f178daa2f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.975.0/treehouse-linux-arm64"
        sha256 "1a1161bcb33dbccddec2404a5fea73383957fe6ed23d43ea39ad90172a0eac67"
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
