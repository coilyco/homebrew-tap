class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.747.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aos-darwin-arm64"
    sha256 "8fc288b0707c4f9061e322f88c9b7a624e6377e8000ef6b6da6b16bc379ab422"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aoscompose-darwin-arm64"
      sha256 "8fc288b0707c4f9061e322f88c9b7a624e6377e8000ef6b6da6b16bc379ab422"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aosguard-darwin-arm64"
      sha256 "16f6d59088efabbb3459893e59580d2ad79858015be18430e5fc4d1a7ace8b72"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f2f17a5b7f06613736ffd416d5137a68897625e807186d2cf1b625dcaeae1ef2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aos-linux-amd64"
      sha256 "8e96571d0791d58cbfa9cc84a5fa18fb915d73a2ed630e48f37fafbb366b99f7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aoscompose-linux-amd64"
        sha256 "8e96571d0791d58cbfa9cc84a5fa18fb915d73a2ed630e48f37fafbb366b99f7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aosguard-linux-amd64"
        sha256 "e5f01b6c3e77a91e603e1e1d71ee398fa6d25b360a04fa48baa31aba2af61500"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/treehouse-linux-amd64"
        sha256 "e2f3c18611fd8dad899951a9fc4b67e30ac9177a02c3879e4d73df74aeee2f03"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aos-linux-arm64"
      sha256 "319d93a9b806760315a33c717f2225ed1579e9215e5720e3458641ab2db33462"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aoscompose-linux-arm64"
        sha256 "319d93a9b806760315a33c717f2225ed1579e9215e5720e3458641ab2db33462"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/aosguard-linux-arm64"
        sha256 "9e2acf0f9b8a8e17cdcd93e20acfd6517a69b09a2fc27dbeb9f3d9924e3027dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.747.0/treehouse-linux-arm64"
        sha256 "34d8389834286815cda302f21ac814fd5865bb48c512b2a16d0b69522c9f0e9d"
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
