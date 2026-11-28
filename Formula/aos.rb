class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.669.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aos-darwin-arm64"
    sha256 "499d5d56a75d319ce4de1fd178400a39178cc69e838d4ce17e74eaf0cf3d8e8d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aoscompose-darwin-arm64"
      sha256 "499d5d56a75d319ce4de1fd178400a39178cc69e838d4ce17e74eaf0cf3d8e8d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aosguard-darwin-arm64"
      sha256 "f9311d19f34364e86477b95ccaeadcee1908265afc3706e188b10baeb1a55ded"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "06812084604613b1435474364e8aa28036123c2d7484dbd5ef7f423a6b2d9f60"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aos-linux-amd64"
      sha256 "efb43f5cb7923aae0c3b4a9d93be818cc3fc54fa1321f8a616bb823f2715c74b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aoscompose-linux-amd64"
        sha256 "efb43f5cb7923aae0c3b4a9d93be818cc3fc54fa1321f8a616bb823f2715c74b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aosguard-linux-amd64"
        sha256 "f6a68806bf0baf016e3737088078ae0eb1dc7f9506f783d886d7973370006684"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aterm-linux-amd64"
        sha256 "5163600519ca9c00b8e7f52cb8c11c052ed601ac4357a7e4fdb057d0fb51696d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aos-linux-arm64"
      sha256 "0ceafe6ce22055a4e13266d84f0e1f743adbc3225644b088db669040a6988be4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aoscompose-linux-arm64"
        sha256 "0ceafe6ce22055a4e13266d84f0e1f743adbc3225644b088db669040a6988be4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aosguard-linux-arm64"
        sha256 "c42851926f21f5d2d558730d281bba4e26632d43c3d1e6179c1dae9608e093f3"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.669.0/aterm-linux-arm64"
        sha256 "f8ebf567bc8331eb8ebf83198ad7bdfdb804bb6c83548dadbd79d9b5b6ccb3de"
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
