class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1092.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/aos-darwin-arm64"
    sha256 "03de6852c831a6e3867eb9925eba76ed2393febfb90e37e7c18f04b1d9590f1d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/aoscompose-darwin-arm64"
      sha256 "03de6852c831a6e3867eb9925eba76ed2393febfb90e37e7c18f04b1d9590f1d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/aosguard-darwin-arm64"
      sha256 "97401f1f2c7d83e99f8b5135154a47b836ad697fcede3acec9054a80da517737"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9025ed12c927b25b99493eeaaeea9a2599ee36261b2861c695bdc6bba9daaa86"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/aos-linux-amd64"
      sha256 "14701fff6b961ff4cb02e950c8357dbf62a79b4f0690fbf7897bf911c674c068"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/aoscompose-linux-amd64"
        sha256 "14701fff6b961ff4cb02e950c8357dbf62a79b4f0690fbf7897bf911c674c068"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/aosguard-linux-amd64"
        sha256 "5d4001b5f7337bb0d5119c8f698a19470cd35e6345144547a777a381b18fa391"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1092.0/treehouse-linux-amd64"
        sha256 "20a83116baec57b65bfdeb166385424fa59b670ece4db49d0c334ecff32d209b"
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
