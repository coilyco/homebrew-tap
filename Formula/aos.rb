class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.958.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aos-darwin-arm64"
    sha256 "32e1e9582fad19df4724983897c30c7cc19840ad6ed77fdea1cab8a6e97f8d8c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aoscompose-darwin-arm64"
      sha256 "32e1e9582fad19df4724983897c30c7cc19840ad6ed77fdea1cab8a6e97f8d8c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aosguard-darwin-arm64"
      sha256 "b02c20c59c5103766e3b62c6d4051e8d518a0a33f595a4fba8cbb55e61dea8e3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c1d3e78337eb583e94226dcdf15db8261ab9d269784dac74b2f8e86be492fa94"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aos-linux-amd64"
      sha256 "28ce8ddc70a6ea4f72930b7d715fdaa867502dd36fbec80c59a0a79b011daee2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aoscompose-linux-amd64"
        sha256 "28ce8ddc70a6ea4f72930b7d715fdaa867502dd36fbec80c59a0a79b011daee2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aosguard-linux-amd64"
        sha256 "ebbf53e4710be9326014973f13a7abd2c6ca924fab762e48bb974ff418bef641"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/treehouse-linux-amd64"
        sha256 "0a3235ea4aa68a9a88a397d5109341cdfcf5467e1efc67b36bf9cd6f69bf3faf"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aos-linux-arm64"
      sha256 "399ed615c01ed8cb0baf0c022d271132d0c3f42dbbe34d95f9bd8c50d4771600"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aoscompose-linux-arm64"
        sha256 "399ed615c01ed8cb0baf0c022d271132d0c3f42dbbe34d95f9bd8c50d4771600"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/aosguard-linux-arm64"
        sha256 "71f228527c9de38d60ddabdce2524ec728c37414e3d060e3942428021e51527d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.958.0/treehouse-linux-arm64"
        sha256 "95c1bfb3f1e1214d4bfcb24530d87b474f85be908921c258de347bfb9b37ceda"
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
