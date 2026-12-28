class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1130.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aos-darwin-arm64"
    sha256 "cd4e8e8f3eb6f0f33d5721d2e94997f7f8824d32940847d0840fa5d0aa668f64"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aoscompose-darwin-arm64"
      sha256 "cd4e8e8f3eb6f0f33d5721d2e94997f7f8824d32940847d0840fa5d0aa668f64"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aosguard-darwin-arm64"
      sha256 "0f75b90c059ae5dedfbeb0cd9c75f6015ad7344d1d3aa04b294ae37bb8f0fdac"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b5cbf12c6fc2d24c65890e20b9df3293346e0f28b142eda892ad02c31f143c44"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aos-linux-amd64"
      sha256 "975736421c894fa3e48a4834201352d932a0fbf45c8050613b8da586b14dafe7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aoscompose-linux-amd64"
        sha256 "975736421c894fa3e48a4834201352d932a0fbf45c8050613b8da586b14dafe7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aosguard-linux-amd64"
        sha256 "f473515d6430f2f51da16623e8fca8800a5279c5309328896936ad90f6088861"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/treehouse-linux-amd64"
        sha256 "25b9f694be3a647edfc03a6fa7fc791434b5697437ac435a32088a5e234e6ae3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aos-linux-arm64"
      sha256 "18b43825da32e785c9cba26449e5c5e77f416025097c9a61c8974425fefb9ca2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aoscompose-linux-arm64"
        sha256 "18b43825da32e785c9cba26449e5c5e77f416025097c9a61c8974425fefb9ca2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/aosguard-linux-arm64"
        sha256 "65e5fc8927f56ff26ec0b32cdb45fb47c3a86d77ad828ad674d32fe0a6145fd7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1130.0/treehouse-linux-arm64"
        sha256 "27756170adaf6a554e7ae39a37a6d10d352986e21d82ba7e288862d0c82f148a"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
