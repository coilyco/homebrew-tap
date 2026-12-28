class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1137.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aos-darwin-arm64"
    sha256 "ee99feb1645d8dec425d8c879d938be049918d0550a0ed0f0893ef7bbb400eb4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aoscompose-darwin-arm64"
      sha256 "ee99feb1645d8dec425d8c879d938be049918d0550a0ed0f0893ef7bbb400eb4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aosguard-darwin-arm64"
      sha256 "2befa7085ef9bec4462a7ef7ecb31f4deac23b6d178c6ff42f3f7eaf0e9ef675"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f7f131a38f6e8c7631a88d58661112acfbbec500d8c60df3ab3007569121136b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aos-linux-amd64"
      sha256 "729123005530e629e7a8830cbc3de7c1f347633c11cf8fa188923a0c5d918d7d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aoscompose-linux-amd64"
        sha256 "729123005530e629e7a8830cbc3de7c1f347633c11cf8fa188923a0c5d918d7d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aosguard-linux-amd64"
        sha256 "53ce763433793f19f731faf9f46d7d9a8c149785a350ebee342c0220882c8265"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/treehouse-linux-amd64"
        sha256 "fa5810cd9968a7d9c8615a50c46d88774bc44f51280ce5c8605c98e02b47d85c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aos-linux-arm64"
      sha256 "4df665db5fcf0c2826811feecadaab7c685d0ed0347b9a73f1de67c23984cb9d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aoscompose-linux-arm64"
        sha256 "4df665db5fcf0c2826811feecadaab7c685d0ed0347b9a73f1de67c23984cb9d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/aosguard-linux-arm64"
        sha256 "8066e7ec2a39a145406dea95a1ad835200b98ae4aaa0c9e97159128a55003c3a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1137.0/treehouse-linux-arm64"
        sha256 "837963843e9be04500cd0ad5c9c5f45ed8b1dc16018d37025a31314663311628"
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
