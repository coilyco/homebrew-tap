class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.932.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aos-darwin-arm64"
    sha256 "6675928d8de75b698ba3960fa3aab5fbdce830535cb72f68a4fd331562769e1b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aoscompose-darwin-arm64"
      sha256 "6675928d8de75b698ba3960fa3aab5fbdce830535cb72f68a4fd331562769e1b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aosguard-darwin-arm64"
      sha256 "41d8dfeee96e482f4fa8c0a67397f131b3392517b8a51ce881fe2d4d15265ae1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "33b7c0035cb8c36df8e943311b3e74c58d6a1b7fdec285581decd8d866a0d1f9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aos-linux-amd64"
      sha256 "44689273c891f0a5dbae14b185a5952ea780b7f9285d9a49bffeebc850b11ab1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aoscompose-linux-amd64"
        sha256 "44689273c891f0a5dbae14b185a5952ea780b7f9285d9a49bffeebc850b11ab1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aosguard-linux-amd64"
        sha256 "8b3f35509c84fa3ec1e672aca67058cb043e8cb6622adf7f1bd36a81624418ff"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/treehouse-linux-amd64"
        sha256 "c1a9967915b009a7f7ab01e4dd584b6388f979df5c1f463cb92dddc8b40809e1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aos-linux-arm64"
      sha256 "f0a7d3ebbaa95c0251984e5d6a3eb22962464dc00dbfaa684484b34fe7977259"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aoscompose-linux-arm64"
        sha256 "f0a7d3ebbaa95c0251984e5d6a3eb22962464dc00dbfaa684484b34fe7977259"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/aosguard-linux-arm64"
        sha256 "db1af3f6ccd90297fd229c969f9091f5debb7fcd44c78f65e7ff790a6fb848f8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.932.0/treehouse-linux-arm64"
        sha256 "bbb52927ccbb6d618873a5aa1e74764ea4961089bb2bc0d65d2036a697a0ab07"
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
