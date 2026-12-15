class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.949.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aos-darwin-arm64"
    sha256 "fd1a8741a9aadc7ced196562ebe72e4feba0fd68ce41c5037f76a00e0412316b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aoscompose-darwin-arm64"
      sha256 "fd1a8741a9aadc7ced196562ebe72e4feba0fd68ce41c5037f76a00e0412316b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aosguard-darwin-arm64"
      sha256 "535c3d8a66cf62f1732f2daf8ee4da3cf938460481ee542caa21e9d33d9f9439"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "61234624dd0e204d41aaa041baea0aac765edcb52e172fd631cd15fe8e17cadf"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aos-linux-amd64"
      sha256 "7aefe78534e7b68af574b487fd7838676c77bfb4c51f9426b53b4bb19b7dd043"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aoscompose-linux-amd64"
        sha256 "7aefe78534e7b68af574b487fd7838676c77bfb4c51f9426b53b4bb19b7dd043"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aosguard-linux-amd64"
        sha256 "892d5ae4a213d35cbed3c58333206b2e7a1ca74da97b4520cef215014a762112"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/treehouse-linux-amd64"
        sha256 "cb841b960da5d39bf000985908f74f3c42812530e236f0ee7c0cae16619c12a8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aos-linux-arm64"
      sha256 "4af749ee656d3a1be78e01f3f7480afcf3c1a5da37400f44c5be9d175ef24ba5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aoscompose-linux-arm64"
        sha256 "4af749ee656d3a1be78e01f3f7480afcf3c1a5da37400f44c5be9d175ef24ba5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/aosguard-linux-arm64"
        sha256 "a62df322c23953818d973b3c4f3abb6e32a4d6ef7c100d92cea82efe238c3b08"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.949.0/treehouse-linux-arm64"
        sha256 "7b5eb8944bb36e29803e157e0484c2784a05baddcc8edb583dd566f0a387fcf6"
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
