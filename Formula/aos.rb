class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.968.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aos-darwin-arm64"
    sha256 "405ded83271a675b6a00d8337eeb36ab6a6dbf563ccef1826584421645ac3ffd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aoscompose-darwin-arm64"
      sha256 "405ded83271a675b6a00d8337eeb36ab6a6dbf563ccef1826584421645ac3ffd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aosguard-darwin-arm64"
      sha256 "821582dace3c189688f7a17623c2f9d8a6fcfa1930067efa0b6f6ca7e222d27f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a8c5180fb4ff3e93fa6a97d6c29da08bcdca4a55051c2872b8251b36059f603c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aos-linux-amd64"
      sha256 "8bf0b21a3d3b9b3db1922d66712f7576b957d7819a316da6b0545dc8f57d8f2d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aoscompose-linux-amd64"
        sha256 "8bf0b21a3d3b9b3db1922d66712f7576b957d7819a316da6b0545dc8f57d8f2d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aosguard-linux-amd64"
        sha256 "a01d0b112f4f215897aedcf348179ac69c42b507d780425142a21ad8c4a8d11e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/treehouse-linux-amd64"
        sha256 "12b735ccdc46cfbc7c3985ca697b83d7c3975058c3cae9a87d9a16cec5bee896"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aos-linux-arm64"
      sha256 "22ae9e041b4e8f998a03c5c1910b0ec02228a2df61094b3ea76d85a658896344"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aoscompose-linux-arm64"
        sha256 "22ae9e041b4e8f998a03c5c1910b0ec02228a2df61094b3ea76d85a658896344"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/aosguard-linux-arm64"
        sha256 "6b193a96da35707ac74146c586541e18572f698001375d06fe382ad89a7dd4be"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.968.0/treehouse-linux-arm64"
        sha256 "c9bb44a20c1e125de53daddfeaa43e194931393506b3eaaeea0b0c3104059174"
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
