class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.814.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aos-darwin-arm64"
    sha256 "a2759ca1a9e674b4f3b5f49f3d2c983d33ca73c650999b63df3788ed9b0448d9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aoscompose-darwin-arm64"
      sha256 "a2759ca1a9e674b4f3b5f49f3d2c983d33ca73c650999b63df3788ed9b0448d9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aosguard-darwin-arm64"
      sha256 "b07bdf9d3f3639ee818b40d0ff9c66994ea3192f86c1d2d9a3f77f8058691c12"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "999555146ec74e4ced38be436eb0e7880bb766079623c3f84cd24a65a776f6c5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aos-linux-amd64"
      sha256 "4e8537398e6d39a8c5166eaed86e86510a98d7863b3ce37383a6f375385be6d8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aoscompose-linux-amd64"
        sha256 "4e8537398e6d39a8c5166eaed86e86510a98d7863b3ce37383a6f375385be6d8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aosguard-linux-amd64"
        sha256 "ae57fd4b6317f9857a359f3c2bd60cbc34e645e201a4965bdebebf71a732d909"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/treehouse-linux-amd64"
        sha256 "3d4175f1adb5a56e81b565a291f3972f50bcd509494e8713cf8ce57b046fb744"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aos-linux-arm64"
      sha256 "142e983bd3727a857a1a8b34024e058f2a1d72f683755ada99fd4933182d2a90"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aoscompose-linux-arm64"
        sha256 "142e983bd3727a857a1a8b34024e058f2a1d72f683755ada99fd4933182d2a90"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/aosguard-linux-arm64"
        sha256 "dc9581f361e5fd7a209d6c7937cb5a9599fb1c43de44d982c0596a042e972d8d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.814.0/treehouse-linux-arm64"
        sha256 "2c2584e32264f815ba159a86c8bc194d5df0f72fcf0930445ea4ee592d7c9c7b"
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
