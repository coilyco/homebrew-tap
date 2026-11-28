class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.676.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aos-darwin-arm64"
    sha256 "7a89c48f8321dc061996650c1c5e846e68e3bed00104da730c106735ecf9be9e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aoscompose-darwin-arm64"
      sha256 "7a89c48f8321dc061996650c1c5e846e68e3bed00104da730c106735ecf9be9e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aosguard-darwin-arm64"
      sha256 "4f80a6aeb957ad48e1ee0b7cb042dd79544b46a1709e489dfd5383acc6028bee"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4d92981b33750eb579c804412c88cdc6d7b074f253ab04fbf01f1f6922dcb696"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aos-linux-amd64"
      sha256 "0e3f54255dfdc63b372441f4ae1f37cd4c2a815c75e5eb4575286796204e5a98"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aoscompose-linux-amd64"
        sha256 "0e3f54255dfdc63b372441f4ae1f37cd4c2a815c75e5eb4575286796204e5a98"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aosguard-linux-amd64"
        sha256 "d4febf6e47e6c52bf2057c90eca9b0fe35257f86f4bd2f5fd82b21ea2c94cb91"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aterm-linux-amd64"
        sha256 "6bf8125d52e4b6a55aed1204c345f5aec40e145cbeabeb2c10e0b3e2d05e7184"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aos-linux-arm64"
      sha256 "3ea893ce2e4b97cea608c67530e8dc12024dc430736d014aababea5e3c17dd36"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aoscompose-linux-arm64"
        sha256 "3ea893ce2e4b97cea608c67530e8dc12024dc430736d014aababea5e3c17dd36"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aosguard-linux-arm64"
        sha256 "9f9b9991aa33fae7b5a6fa602f11919a73aa91785a5634471c9ce057b4a16d4a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.676.0/aterm-linux-arm64"
        sha256 "5cd9098968ca01ffb424d65317309059fd876a8ac6a80107a0353acd10642355"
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
