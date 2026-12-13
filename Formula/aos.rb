class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.833.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aos-darwin-arm64"
    sha256 "056ae011521c4fb2381961ad27d7218c83da6a2afd436018693d96604a91576e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aoscompose-darwin-arm64"
      sha256 "056ae011521c4fb2381961ad27d7218c83da6a2afd436018693d96604a91576e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aosguard-darwin-arm64"
      sha256 "05372a41a0ca58700086671a3ad925233c6c3750b3a5032194b62e9516ee34cf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3f402845407f7118c24956884862dce22b86b1badca51f69ff67ed27c45ef198"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aos-linux-amd64"
      sha256 "d48f3533d398e13628f128af85ed71cc6fbf64bd8408cf03ee69e2fecf68c30f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aoscompose-linux-amd64"
        sha256 "d48f3533d398e13628f128af85ed71cc6fbf64bd8408cf03ee69e2fecf68c30f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aosguard-linux-amd64"
        sha256 "82ce81c2227cbef57b35af6372b140b9686863e0cbdf3871b5e52e9b1e18b72d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/treehouse-linux-amd64"
        sha256 "b60cc2a39dead45148f2eafd463ffb1758b5ad02836a1b9b2dba4e9d1cba02fe"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aos-linux-arm64"
      sha256 "a294dc65b4a42b3de517a1e49f6389a9d403dea66a71d88120cd131a00b5b15e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aoscompose-linux-arm64"
        sha256 "a294dc65b4a42b3de517a1e49f6389a9d403dea66a71d88120cd131a00b5b15e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/aosguard-linux-arm64"
        sha256 "28a93cabbefa364047b6c929ff3d85dacb1767b8323df8f31916b917e777c0ec"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.833.0/treehouse-linux-arm64"
        sha256 "18b06936a7b4563b069b2111ca0ca5941eb81adba48df01ccd0757e6209241d9"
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
