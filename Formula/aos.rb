class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1174.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aos-darwin-arm64"
    sha256 "17297887df7f08b7591f119f01da09759f4e99a2537057fde8c94bb11b752ef1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aoscompose-darwin-arm64"
      sha256 "17297887df7f08b7591f119f01da09759f4e99a2537057fde8c94bb11b752ef1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aosguard-darwin-arm64"
      sha256 "065829835446824ab61b1dedb1f5dee54b47a5576d947574145198c355ae0e24"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "45b7eac4b1f1362cb8a84d9f55e57b03e364ea8e4dbff4c6645c74893f8a3d57"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aos-linux-amd64"
      sha256 "8393fb722f650f9b26d006798ef6c9fa864c3091eb63a307e69927ff37aeb2e2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aoscompose-linux-amd64"
        sha256 "8393fb722f650f9b26d006798ef6c9fa864c3091eb63a307e69927ff37aeb2e2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aosguard-linux-amd64"
        sha256 "e854d1f00f94d9392db850eea98e5b0c6bf5eb8518a4b5912a2764efd216c02f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/treehouse-linux-amd64"
        sha256 "a5f331ac96efc2c64749a78446395145e57e81fa288cd6cc2f5890b8d4f6ff7d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aos-linux-arm64"
      sha256 "ccfb890a3870aa74fc38d636ed9d061486446aa116f673f8058560f5806c1bfe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aoscompose-linux-arm64"
        sha256 "ccfb890a3870aa74fc38d636ed9d061486446aa116f673f8058560f5806c1bfe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/aosguard-linux-arm64"
        sha256 "27d48c19458c467f6e1a9feb9125ce0c4fbbea1d0a3f22696f9326ddcb088d0a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1174.0/treehouse-linux-arm64"
        sha256 "998b081cd691336d81df4334793fa950f13173f45dbf04645180a170cfe4bef5"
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
