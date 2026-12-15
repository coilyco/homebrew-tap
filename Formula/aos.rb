class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.940.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aos-darwin-arm64"
    sha256 "ecbe2c1a29fd6ff9bab3ed49663f015a452bfa280d8c4a777fd1fe6e3f648189"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aoscompose-darwin-arm64"
      sha256 "ecbe2c1a29fd6ff9bab3ed49663f015a452bfa280d8c4a777fd1fe6e3f648189"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aosguard-darwin-arm64"
      sha256 "f58b732363f93502637f40e8c12598eee3cdc839342a7c262e227e46e9fda62b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0b1083ad170ab6237f9c2d2c6ca3c71bae8b9c3204b7f6f6fc2a2bc2a1d4e00b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aos-linux-amd64"
      sha256 "ac2120be282bf26d4d7bd35c44df211675c44c9ecdf331b799c4ffe6e26ad3f0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aoscompose-linux-amd64"
        sha256 "ac2120be282bf26d4d7bd35c44df211675c44c9ecdf331b799c4ffe6e26ad3f0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aosguard-linux-amd64"
        sha256 "15135dff52c2aefc10d67f2f423c78b9185aefcf036260dda44e071b20ad62b1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/treehouse-linux-amd64"
        sha256 "f45d5a2bd4f69edae46ae43e3dc7e883bdb6a472618ca6bb5269f54f333e9117"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aos-linux-arm64"
      sha256 "e7ca35f961dbece1915b5485fb7ce1db95d17112555c60c1e3464c88ce4e4c17"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aoscompose-linux-arm64"
        sha256 "e7ca35f961dbece1915b5485fb7ce1db95d17112555c60c1e3464c88ce4e4c17"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/aosguard-linux-arm64"
        sha256 "fc3c77b5f10295113eb42bc3ad04714fcd79ee63358ffe06957692a70ce711d4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.940.0/treehouse-linux-arm64"
        sha256 "ff03bae860221fe5bfe4c7024acddb5e3cbcc1b83acb7ef86b919b7080f94a05"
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
