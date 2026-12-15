class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.947.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aos-darwin-arm64"
    sha256 "fb54de47f1ac9695e0415768cc42e04ab012e7db14db5badac6fa553b124a53b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aoscompose-darwin-arm64"
      sha256 "fb54de47f1ac9695e0415768cc42e04ab012e7db14db5badac6fa553b124a53b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aosguard-darwin-arm64"
      sha256 "5b5279928010cc578e9e31e34daee883f9fc23d478f6ea20ce02686ff4e01dbe"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5a262bcb4f719926c1490a4b3afe65ed75e7c8329b3dff8760a1c4e103f035e5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aos-linux-amd64"
      sha256 "11fc976c1a83e327b228f03ac6100f343d1dfbdfa8187011161de61e1eb05860"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aoscompose-linux-amd64"
        sha256 "11fc976c1a83e327b228f03ac6100f343d1dfbdfa8187011161de61e1eb05860"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aosguard-linux-amd64"
        sha256 "960d6c169169e0c88851c34c31f2ad06f04e452511fd0a5caee285a9c8a44c28"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/treehouse-linux-amd64"
        sha256 "8e34bf3e609a8735c7fd36c272a26a7db15d8e820588cdc6e36d640d0cc83a89"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aos-linux-arm64"
      sha256 "deb69982f24189f2c6176e93f51142a61149cc3f83de53c293cbd37921e8dfb3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aoscompose-linux-arm64"
        sha256 "deb69982f24189f2c6176e93f51142a61149cc3f83de53c293cbd37921e8dfb3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/aosguard-linux-arm64"
        sha256 "5f86a73c52e05990d61168abdd258330da3110cf0cbc7bc30adf09e6ee1b044e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.947.0/treehouse-linux-arm64"
        sha256 "5d878aec5c59f48360985aa39c64f428f36714060c48d94fc1bf78970721750c"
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
