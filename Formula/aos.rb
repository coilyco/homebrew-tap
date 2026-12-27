class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1089.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/aos-darwin-arm64"
    sha256 "5e2a423e5753f50a173f9b4b6094fff9722a050ef9a095dc3c56c2fc1c01f44c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/aoscompose-darwin-arm64"
      sha256 "5e2a423e5753f50a173f9b4b6094fff9722a050ef9a095dc3c56c2fc1c01f44c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/aosguard-darwin-arm64"
      sha256 "f7d1af9ec2cd35c6bce01697908936c525d05a75a62c450499e64366589c3dcc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "99b785b0c7e617a2518c34b2dee6aebaa7250e0a0153d19b0ce2e1d9dc7937f5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/aos-linux-amd64"
      sha256 "4bcb39a3753ebfaf92d39621b1474f576647e092d08dab1bc326d7c1a1f927bb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/aoscompose-linux-amd64"
        sha256 "4bcb39a3753ebfaf92d39621b1474f576647e092d08dab1bc326d7c1a1f927bb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/aosguard-linux-amd64"
        sha256 "3b9b175ea264779b89fc63a0de7fc4dfabc8bd794befe49b68507540f477b85c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1089.0/treehouse-linux-amd64"
        sha256 "30ac80beb6406644f849192ed1d915108884cfabed760ea482874e0423e9f99c"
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
