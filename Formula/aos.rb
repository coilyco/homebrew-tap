class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1099.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/aos-darwin-arm64"
    sha256 "a364c2881a336a1de687f0ae43bd78bb9a6c0d67590d3c564659a5f634cb9065"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/aoscompose-darwin-arm64"
      sha256 "a364c2881a336a1de687f0ae43bd78bb9a6c0d67590d3c564659a5f634cb9065"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/aosguard-darwin-arm64"
      sha256 "9e5e07d217be95bfd6720155142c68aaaaa15995f19ab34a4acf8f217d0cdcb5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bc13606bc2250cf93d789db3d46ede66f052c82f163017d847e7cd6f290b5cfd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/aos-linux-amd64"
      sha256 "83cc58b9790caf6e1cb4cbf9bfd3ade2904ebcbaa087652d4efb8d6b12188b4c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/aoscompose-linux-amd64"
        sha256 "83cc58b9790caf6e1cb4cbf9bfd3ade2904ebcbaa087652d4efb8d6b12188b4c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/aosguard-linux-amd64"
        sha256 "2572ca827c0453e8869b68dba3112669d95c2bcaf5f5d497f22618a7656701af"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1099.0/treehouse-linux-amd64"
        sha256 "94772966973975a01256dbcbebb5d4b7a26392a3e0dee30e71e08fa620507e8a"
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
