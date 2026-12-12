class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.823.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aos-darwin-arm64"
    sha256 "3bc536987dfa4dd5aee42d444baed21d0a69fa4fbfc41201cbaf6fdaf679cb41"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aoscompose-darwin-arm64"
      sha256 "3bc536987dfa4dd5aee42d444baed21d0a69fa4fbfc41201cbaf6fdaf679cb41"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aosguard-darwin-arm64"
      sha256 "7547f3c5541d876e7bdba19068200856003fc8d70db871964ad64d340179091d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1e7ea8ecba95449ece4f97ea8978baae25a6b4cc29104e9ba7e4753db89c9216"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aos-linux-amd64"
      sha256 "b0282c07027c959b2b38d4f9185c63405fe680632a7d5a158bb3d8e90d72bc04"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aoscompose-linux-amd64"
        sha256 "b0282c07027c959b2b38d4f9185c63405fe680632a7d5a158bb3d8e90d72bc04"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aosguard-linux-amd64"
        sha256 "dbb744151b223c5ebc56e03b7de60ad5cb4f3a94e530d108e1fec1253ccd3b64"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/treehouse-linux-amd64"
        sha256 "32eb1fd1b909b8f0e6fd812203922303f1d01aa7c60e4ef594b3a62a0545b37f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aos-linux-arm64"
      sha256 "277eca01fa71ef735381ab88f7d32aa2d72c7550564ed7937243d25ce67bb034"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aoscompose-linux-arm64"
        sha256 "277eca01fa71ef735381ab88f7d32aa2d72c7550564ed7937243d25ce67bb034"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/aosguard-linux-arm64"
        sha256 "738049aaaca94a22cfaeedcb9d2e60db3fda71d22f28967ec6593213403ff814"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.823.0/treehouse-linux-arm64"
        sha256 "31d6deaac7f91b5980062bb1024745ed4c7a9b0fc1b6b412b3d93bf100f8a251"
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
