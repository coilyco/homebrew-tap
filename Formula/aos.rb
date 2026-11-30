class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.731.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aos-darwin-arm64"
    sha256 "97d87515911df197052ed0ed18e0d439488b8b60dc4424a3e35018d6053846ab"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aoscompose-darwin-arm64"
      sha256 "97d87515911df197052ed0ed18e0d439488b8b60dc4424a3e35018d6053846ab"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aosguard-darwin-arm64"
      sha256 "d21e4089c796bf3b65bc042f422db0972bda36957c124f826853a687cec4192e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8aa6e29c61fb8cec421a7e312b251027ae15c1925557c72338425db4ef541549"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aos-linux-amd64"
      sha256 "a402eac00aa180e9a40100a39a24cabb5c0fb3490c5a66876a86d006634ec34e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aoscompose-linux-amd64"
        sha256 "a402eac00aa180e9a40100a39a24cabb5c0fb3490c5a66876a86d006634ec34e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aosguard-linux-amd64"
        sha256 "f3636e07f886b60453c682c58b2f1562bd79d6ca72f1a2d892f3681b691ec7a1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/treehouse-linux-amd64"
        sha256 "dbfa6f818c85864f4a6c4be940222f24707b9103d2201185916c8eeb8dfe064f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aos-linux-arm64"
      sha256 "b40c105f9094b55108afacd5d0e3dd254be7afa5c3d7d760db4cce63beb0d1cd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aoscompose-linux-arm64"
        sha256 "b40c105f9094b55108afacd5d0e3dd254be7afa5c3d7d760db4cce63beb0d1cd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/aosguard-linux-arm64"
        sha256 "311ab6892e9e567cf1612029ac7c7f2cd4471033d9e5e4ec9c20714ede4ad05a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.731.0/treehouse-linux-arm64"
        sha256 "daa6212b4590bdd923c6c362e90a52c4c86c8736bbe5425f8d2c838a6734e2fd"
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
