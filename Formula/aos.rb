class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.828.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aos-darwin-arm64"
    sha256 "a91989d8d13ca507d07cf12432d88f4fb15a7e3fb47c3968b7503fd1caa9d686"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aoscompose-darwin-arm64"
      sha256 "a91989d8d13ca507d07cf12432d88f4fb15a7e3fb47c3968b7503fd1caa9d686"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aosguard-darwin-arm64"
      sha256 "731793feba3c457c673fbdfe204b0020425acfb0bd0d8f53f9255883d642cf1e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "425952d99483cb5c08abbf0b6cd38e55d7fe01a13f7e266497d43a0b5d970dc2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aos-linux-amd64"
      sha256 "cfff87435393f5845078b245b5697a37b59a5717beb2f96123be853a3c3d962a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aoscompose-linux-amd64"
        sha256 "cfff87435393f5845078b245b5697a37b59a5717beb2f96123be853a3c3d962a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aosguard-linux-amd64"
        sha256 "d6d26a8e522bbb809608ee17c276167e680a9f4c957909a459560ebdfbeb554a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/treehouse-linux-amd64"
        sha256 "de291cbfad7ae81a53e8851bc96e4f68d360bb90a8382f3f8df760b400f1924e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aos-linux-arm64"
      sha256 "3470511654826ca2052f3e02e7e28129b4033d9299817cd7b9370b5f3a41f04d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aoscompose-linux-arm64"
        sha256 "3470511654826ca2052f3e02e7e28129b4033d9299817cd7b9370b5f3a41f04d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/aosguard-linux-arm64"
        sha256 "023b660322337972e54a9ee22f456d135c84a77cfd51ed22734d66f029ee1520"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.828.0/treehouse-linux-arm64"
        sha256 "274292ed3d0c037929848c557d0e2e3d0c49129dd818a3056dd99513dcc88271"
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
