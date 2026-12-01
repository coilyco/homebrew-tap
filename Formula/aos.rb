class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.738.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aos-darwin-arm64"
    sha256 "d145cf67881448e86bd5e0d76dcf9891a1037035c9a954aeb126cb09749f05c0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aoscompose-darwin-arm64"
      sha256 "d145cf67881448e86bd5e0d76dcf9891a1037035c9a954aeb126cb09749f05c0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aosguard-darwin-arm64"
      sha256 "ac8a1678eb3b1717e3487e2633a1b43673de2706b0d9cdb379932d54bab72980"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5d5eac5d03d82641712cc6b952e18455565e31d9c232b41d1bda1acfc097b048"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aos-linux-amd64"
      sha256 "4515a388b0c386a3b5ca625d8c705a0990e24cea8e62266c28c971557ecd7b76"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aoscompose-linux-amd64"
        sha256 "4515a388b0c386a3b5ca625d8c705a0990e24cea8e62266c28c971557ecd7b76"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aosguard-linux-amd64"
        sha256 "9689a4c66731ae1d471608ef2da6cc207f500c3c1badeb692c426156f7aeef4f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/treehouse-linux-amd64"
        sha256 "80b60513cb8d7d21f12f7ab61bb3debae94380d3942042b254d88db8695168f3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aos-linux-arm64"
      sha256 "83343b5e6f6c7e894adae061c507a33bbfafcabe0f938dafd6946b7faf86736e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aoscompose-linux-arm64"
        sha256 "83343b5e6f6c7e894adae061c507a33bbfafcabe0f938dafd6946b7faf86736e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/aosguard-linux-arm64"
        sha256 "3e0196a16bd432473526033033709a7889ac1d1828149f05b65f8c2980a8946c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.738.0/treehouse-linux-arm64"
        sha256 "f63a29ac3b983166ac98ce12cdb90e45b55b859d686ad6388c5309282bcb4ae6"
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
