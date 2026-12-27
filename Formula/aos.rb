class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1112.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aos-darwin-arm64"
    sha256 "3fd656e55dea3aeba0179c750f7757f71d2b43e0afd71bf9859f617b5c6e07b8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aoscompose-darwin-arm64"
      sha256 "3fd656e55dea3aeba0179c750f7757f71d2b43e0afd71bf9859f617b5c6e07b8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aosguard-darwin-arm64"
      sha256 "d62d8a18faa8a42a7372992fdfeeae636e2f143f0d06e126a5d44997999ef01e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c95f838a974abd6b793fe96d67446c1fc206fee52e241e8cd72e8be933951487"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aos-linux-amd64"
      sha256 "6dc54e94008c3af4c3d2a501c701daad4a9e5f77ac75ef93ecde2f2c24b79813"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aoscompose-linux-amd64"
        sha256 "6dc54e94008c3af4c3d2a501c701daad4a9e5f77ac75ef93ecde2f2c24b79813"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aosguard-linux-amd64"
        sha256 "e106b09ecabc079bcd352577821c0ed23fc1410bb5b1bcc1246effa06e339f66"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/treehouse-linux-amd64"
        sha256 "0844db5d01261cf177675f8291b1d2c688d1610c937b0427a584c99f66a3f3e1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aos-linux-arm64"
      sha256 "ec483aa96ba225529f027d502811ef0da6d51dac22d6ca024a6f174840acb51b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aoscompose-linux-arm64"
        sha256 "ec483aa96ba225529f027d502811ef0da6d51dac22d6ca024a6f174840acb51b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/aosguard-linux-arm64"
        sha256 "f171259df3685540469532b6dbcc23eec1d4b566a59c7a2859711db448806470"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1112.0/treehouse-linux-arm64"
        sha256 "838bcc2aa7bbe798d40cd7c363e2f5cd6af5d087489a4b6e7915c2a356583828"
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
