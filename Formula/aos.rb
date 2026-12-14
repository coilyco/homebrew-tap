class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.909.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aos-darwin-arm64"
    sha256 "af0e7596a03139e73b34af2b6c0793b019757a2e6a8b3bd10dff6aa7509b7b76"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aoscompose-darwin-arm64"
      sha256 "af0e7596a03139e73b34af2b6c0793b019757a2e6a8b3bd10dff6aa7509b7b76"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aosguard-darwin-arm64"
      sha256 "2fb48e4225f28da22831fd02b11ac11806bfb5030080551977db288a5369cc1b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ce47165a2bd93e1519c895a3653ee1c953b66e7c4048757f00744b35b08886de"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aos-linux-amd64"
      sha256 "8dcf7fd5ce84d13ebd7730f0f9fc902f3c2ebb58730eb856c90f0f164e344fb7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aoscompose-linux-amd64"
        sha256 "8dcf7fd5ce84d13ebd7730f0f9fc902f3c2ebb58730eb856c90f0f164e344fb7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aosguard-linux-amd64"
        sha256 "fabeef65bd995dcd18466e1833d84bded04db28bac56c1b2bfd4acab194ead0f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/treehouse-linux-amd64"
        sha256 "7079e86670d70d1b2898310e15ae1472233ac7627732befea2c5855dc0973963"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aos-linux-arm64"
      sha256 "fd05621a96a5a2031eb0d223fe54c70c44b0954ea6b2f9371d758b479cebc6bd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aoscompose-linux-arm64"
        sha256 "fd05621a96a5a2031eb0d223fe54c70c44b0954ea6b2f9371d758b479cebc6bd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/aosguard-linux-arm64"
        sha256 "82b3fee0639e56209a8f83bc75399eb214314689330f0b506c4993182c71a184"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.909.0/treehouse-linux-arm64"
        sha256 "6b0b34f7203722edd33a78a7025118cce6f9b5c0362cc7135276c9688cdbef13"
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
