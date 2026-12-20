class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1010.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aos-darwin-arm64"
    sha256 "b2586803221c306ea071af8c78cd5612a0564ab8ebad38784ee444fd10b5bcb5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aoscompose-darwin-arm64"
      sha256 "b2586803221c306ea071af8c78cd5612a0564ab8ebad38784ee444fd10b5bcb5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aosguard-darwin-arm64"
      sha256 "0c6c2c7369c5dc358bd158cbff6a535436f738d6d244cf1f9598ddf8f6d4408c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b1e738d1a041173930c44acfe9d80213c3907bd99c6f65e077b9e335de68e22e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aos-linux-amd64"
      sha256 "a8f975532e3fd6a99c35b72b1ec4e0f3771a7e06441b587e28f6068d322ebaf0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aoscompose-linux-amd64"
        sha256 "a8f975532e3fd6a99c35b72b1ec4e0f3771a7e06441b587e28f6068d322ebaf0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aosguard-linux-amd64"
        sha256 "c17c755cdd8eb51515e3e6c199d4fb7c5c1bcfe0f427ecd55009278768cc25f9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/treehouse-linux-amd64"
        sha256 "8cff23e75696b7866a71b97a7b73ef2128a2ffe1eb8a8a0f020ff02f3e8bf2ce"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aos-linux-arm64"
      sha256 "84f9e87a6a4460b18ad2b42760dae600a7ff6fe06297b93b9594e122d4698030"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aoscompose-linux-arm64"
        sha256 "84f9e87a6a4460b18ad2b42760dae600a7ff6fe06297b93b9594e122d4698030"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/aosguard-linux-arm64"
        sha256 "8a551103a66324215395f46f8ac5456189269d2194a63ee5b7dec453710f3802"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1010.0/treehouse-linux-arm64"
        sha256 "adb4a8fb5b9d509c3b9d9a4403396423e235c04b0af672415135b00879625388"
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
