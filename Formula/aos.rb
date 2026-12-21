class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1056.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aos-darwin-arm64"
    sha256 "bd730620a84cac48ca64eb1e261d15881ae53915fdf3dc8fb5efee5e0fd84b5b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aoscompose-darwin-arm64"
      sha256 "bd730620a84cac48ca64eb1e261d15881ae53915fdf3dc8fb5efee5e0fd84b5b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aosguard-darwin-arm64"
      sha256 "43fb17f1ea7536005d797b64f11827bf3b952b026200b3e2e3a2c16a40973cdf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d6b75d0efce83f3650c72a6e360561e4e43e39e189369b4a52d3c6b9f97e1085"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aos-linux-amd64"
      sha256 "842143a56c2093a0196fecca97cde51e2af2b57d6270181e461769ad8cbf373c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aoscompose-linux-amd64"
        sha256 "842143a56c2093a0196fecca97cde51e2af2b57d6270181e461769ad8cbf373c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aosguard-linux-amd64"
        sha256 "5c150d181079b7d77dab10a23b9be43837a0bd21e7bfc12ef03a799fcc7caaff"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/treehouse-linux-amd64"
        sha256 "819ce10cc9c992992945d0ef9b1d07600c408c00676d68afebd982b54276e7ad"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aos-linux-arm64"
      sha256 "b166bba8fbfe0dc547cb2498c1a1a30569c16d744118882fd2ceb829b4cd4089"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aoscompose-linux-arm64"
        sha256 "b166bba8fbfe0dc547cb2498c1a1a30569c16d744118882fd2ceb829b4cd4089"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/aosguard-linux-arm64"
        sha256 "e72bd600d6b84235177bcf625c2f074194411dd0b0b802840602a7987eac35ee"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1056.0/treehouse-linux-arm64"
        sha256 "75ee9839a11e93125f79ebb18c6685a0cc732a0a4831e5772328f69acc6e911c"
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
