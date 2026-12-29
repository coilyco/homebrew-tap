class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1169.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aos-darwin-arm64"
    sha256 "1e2e67c9c03e59524e51e93284070319db6c299ba86d21b47ea3f73ec4524977"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aoscompose-darwin-arm64"
      sha256 "1e2e67c9c03e59524e51e93284070319db6c299ba86d21b47ea3f73ec4524977"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aosguard-darwin-arm64"
      sha256 "bb6641747e76906ac5ad5c6eb8ed3227c89f49dc6cbc435f91ed259b389205b6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ab24ab5ca46d59f284f495f728c7ae525ea38bb1cc35de64b436d78290cb3efe"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aos-linux-amd64"
      sha256 "90e90e7bf1c2d604333ce88bfed34cc10639a10a682f5600baec5d508eb95617"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aoscompose-linux-amd64"
        sha256 "90e90e7bf1c2d604333ce88bfed34cc10639a10a682f5600baec5d508eb95617"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aosguard-linux-amd64"
        sha256 "091c30a9959692ed7ec0ddcffb3066803ccece5d91e385f277075c6244bf801d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/treehouse-linux-amd64"
        sha256 "cfbf32b74703b000d0547807d9a3bb7601d9efec9e7a58bf6638d868f26085bb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aos-linux-arm64"
      sha256 "821d2e174ea26220284f79d7a849944584200fea9af8bf1a9f1db988e2b5b03b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aoscompose-linux-arm64"
        sha256 "821d2e174ea26220284f79d7a849944584200fea9af8bf1a9f1db988e2b5b03b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/aosguard-linux-arm64"
        sha256 "76bbb31969f30884892597c851063dff851115f69a816e053522aa00ec0ba50d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1169.0/treehouse-linux-arm64"
        sha256 "5a1cdf461bcc61fa5bea808629b8b1358bded5d8a9ee02a4e7b6453565be558f"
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
