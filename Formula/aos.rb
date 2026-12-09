class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.794.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aos-darwin-arm64"
    sha256 "f9bfe4f1ff88b2646758468a3d52309183debc15f329dec061b178e94c358917"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aoscompose-darwin-arm64"
      sha256 "f9bfe4f1ff88b2646758468a3d52309183debc15f329dec061b178e94c358917"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aosguard-darwin-arm64"
      sha256 "1ab829a9eb2c62e7914458e60266f3cf46d9827782c60333118117c46079f16a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "781f83cd0e894b271afced5eb6de7f50a240b94d6e7153d97785ff1c426a4d45"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aos-linux-amd64"
      sha256 "4c05be671eb5f87918b3bd6c81a76794f3fd9f7cac92897294261c8a722610a5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aoscompose-linux-amd64"
        sha256 "4c05be671eb5f87918b3bd6c81a76794f3fd9f7cac92897294261c8a722610a5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aosguard-linux-amd64"
        sha256 "2428bca6e2b0e372bd3f7cd7bbb108c8226f533a26c59ae06c6ade97b46a905a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/treehouse-linux-amd64"
        sha256 "92f8b09bbad710d24b2b43677230dc1faf34c3900379ddc2be3173fb2947e667"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aos-linux-arm64"
      sha256 "89223e9abcfd7d67425b1e708d54a632540cde7df725b06eed4d119184eb6856"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aoscompose-linux-arm64"
        sha256 "89223e9abcfd7d67425b1e708d54a632540cde7df725b06eed4d119184eb6856"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/aosguard-linux-arm64"
        sha256 "8aef01e73485d3c14b599f2fa42bf4eff8f6beed2376f399daa9fe8b3b5b4627"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.794.0/treehouse-linux-arm64"
        sha256 "b1d02ffd4a530bb2ae6f8b287d05b26feae8842f7cabda186be0a363b9986e25"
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
