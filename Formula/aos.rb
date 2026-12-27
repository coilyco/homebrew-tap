class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1063.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aos-darwin-arm64"
    sha256 "5186f55e190048b3ce5589e20d408f18b73dee4f7a767ce8e23b28bce3b0e682"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aoscompose-darwin-arm64"
      sha256 "5186f55e190048b3ce5589e20d408f18b73dee4f7a767ce8e23b28bce3b0e682"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aosguard-darwin-arm64"
      sha256 "49ad8aa903be1ca7123c1f6e3045532a76e9c988663a4c795b9d8dcdfc0e1d23"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3a3285aec401d84fcff262c787241755db41530c864d526555e30064cf436fec"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aos-linux-amd64"
      sha256 "9bb0226322f74d49d3a7f25fc3bad6d9859d0c734341c6275a8ba7ad088a71f2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aoscompose-linux-amd64"
        sha256 "9bb0226322f74d49d3a7f25fc3bad6d9859d0c734341c6275a8ba7ad088a71f2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aosguard-linux-amd64"
        sha256 "4c5c8fd901a92125c56efad28a94f0fbf74445ed3f3f61d8f87ca0ef736c6d39"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/treehouse-linux-amd64"
        sha256 "d65d7bce1b16119c67cbe58c404dabcc32d3f8b1be7bb34a1dd036945c971d4e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aos-linux-arm64"
      sha256 "3b996d140cb85ba747e2647872a421553ebc5444bc2cc6fbc208a12d58c3a035"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aoscompose-linux-arm64"
        sha256 "3b996d140cb85ba747e2647872a421553ebc5444bc2cc6fbc208a12d58c3a035"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/aosguard-linux-arm64"
        sha256 "e14603be915a6b3a8a2271f13bdf1e3d3cd6f4853e12209d6e9d8da7c3697651"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1063.0/treehouse-linux-arm64"
        sha256 "5485a8057bd23eccf225bed46a7d52c8bd4d8926d6c0ba6ae57a534ccf24ee3c"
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
