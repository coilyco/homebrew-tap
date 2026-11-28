class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.662.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aos-darwin-arm64"
    sha256 "10a3165fbf9bc6f6328e05c23e93fd2b881452736f00a938ce2afff27f234c66"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aoscompose-darwin-arm64"
      sha256 "10a3165fbf9bc6f6328e05c23e93fd2b881452736f00a938ce2afff27f234c66"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aosguard-darwin-arm64"
      sha256 "2c8e99dee657d7309069c636c7e138aaa4961020105ea3d0e1638d7b60e079bc"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "94140f2bb60bd33c1b27acf66db6557dc20f34c52ab32afa160a82b0b811d456"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aos-linux-amd64"
      sha256 "587d1b8ad2df48e12b84c104c58dea04805fce0f58c2304d9a83502703b64fe9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aoscompose-linux-amd64"
        sha256 "587d1b8ad2df48e12b84c104c58dea04805fce0f58c2304d9a83502703b64fe9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aosguard-linux-amd64"
        sha256 "69fcd8f28fa1649294f436daa719e1392ecab68e0a3feb5750b6a9ddd2a4f626"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aterm-linux-amd64"
        sha256 "80df8dbc913eb04bfd49675851065d0f796ee3f22bce674ebe0b9201a802d934"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aos-linux-arm64"
      sha256 "41fc63d7ff4ef7a18d5db8537d1fb2eebf680b81c540b6965e881548fdd536b9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aoscompose-linux-arm64"
        sha256 "41fc63d7ff4ef7a18d5db8537d1fb2eebf680b81c540b6965e881548fdd536b9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aosguard-linux-arm64"
        sha256 "b59a4b4aa12d20f5b09ae95258d9bf6c8af828bbd93c4300bd6712ff635b0cba"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.662.0/aterm-linux-arm64"
        sha256 "4b44e740a77cd755d3d94a868837c14a3075414227cd8a8e12f42bbadda81a3d"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
