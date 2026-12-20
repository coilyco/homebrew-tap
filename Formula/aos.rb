class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1030.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aos-darwin-arm64"
    sha256 "1d8106a8698bbaae497a255ea494e2b09b47dac121d79f34b1e92862c5be2bce"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aoscompose-darwin-arm64"
      sha256 "1d8106a8698bbaae497a255ea494e2b09b47dac121d79f34b1e92862c5be2bce"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aosguard-darwin-arm64"
      sha256 "9bff40802365b9d5370dcde37b020ec1c5eb615754a48a037c98f1df515ed5a4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3af8f9b794ad240f69dd53dc73a2d8a855e8bcb7a9db146f2cde3847455d3081"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aos-linux-amd64"
      sha256 "ad04033a4985bd4e99242d192d2f3378ba70023a112068f853b74d2c43345c01"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aoscompose-linux-amd64"
        sha256 "ad04033a4985bd4e99242d192d2f3378ba70023a112068f853b74d2c43345c01"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aosguard-linux-amd64"
        sha256 "c95f12d0c965517565df4d9345780c70e1e23ce399ca91d10c85140b9d773dbf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/treehouse-linux-amd64"
        sha256 "55d760abacd37bf04bc9ac3296a79b92a211263d07b80f85d9ef5464222558a0"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aos-linux-arm64"
      sha256 "f14048eb40eef3b0b046b8e3a11d96435ac0bf7a902e2e76d9f2310922fbc4af"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aoscompose-linux-arm64"
        sha256 "f14048eb40eef3b0b046b8e3a11d96435ac0bf7a902e2e76d9f2310922fbc4af"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/aosguard-linux-arm64"
        sha256 "62d667982e447c219a6438fc6eb300417c89aa5100ef802a01a0c11306c74ffb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1030.0/treehouse-linux-arm64"
        sha256 "4f031edc9e6002444c371243c9e634693f2174513df6779a2a9a05db6c9d5191"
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
