class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.652.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aos-darwin-arm64"
    sha256 "95c940a5a2cd43fd94c5ad7bb88caa8e9ed11a87645b1ffe425863d2fd490547"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aoscompose-darwin-arm64"
      sha256 "95c940a5a2cd43fd94c5ad7bb88caa8e9ed11a87645b1ffe425863d2fd490547"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aosguard-darwin-arm64"
      sha256 "aac086481591de0c7234b0b158119575ce22e90586c9c1ad86b54cd531088ea5"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "99b1faf006552dff67a1f568977f819a7f8e3406b596ecb2f89954b00ddc37d3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aos-linux-amd64"
      sha256 "28ff8d9ce72502c09ae09ad7bef8d281538d0c0caa80af7e0742fa81292e7106"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aoscompose-linux-amd64"
        sha256 "28ff8d9ce72502c09ae09ad7bef8d281538d0c0caa80af7e0742fa81292e7106"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aosguard-linux-amd64"
        sha256 "8fdce419c7118882addd4ab1265fe4a81a496f8d2c1f9a6e4afab36b763d3b80"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aterm-linux-amd64"
        sha256 "32198b16237e186cecf54ee986d02f6aeafcd1d83f28b997f3881ac07bcc30c6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aos-linux-arm64"
      sha256 "f627e03860625fcc4fb126adeae3d88ff6d5eefd41820aae9de69aeed74c85ba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aoscompose-linux-arm64"
        sha256 "f627e03860625fcc4fb126adeae3d88ff6d5eefd41820aae9de69aeed74c85ba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aosguard-linux-arm64"
        sha256 "7bc3d3fe64a67853f014a790de3a8b2ede6a43c1d940acaaeae72c5f3e419b14"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.652.0/aterm-linux-arm64"
        sha256 "6e8f148acb28d1d9b48c6c73bfa04006357f7d8edbb7c7595df9216dc86532be"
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
