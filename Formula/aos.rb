class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1041.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aos-darwin-arm64"
    sha256 "226c32336d717f06bd3258810b650ca2236fccdc934facd157746ab9db858994"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aoscompose-darwin-arm64"
      sha256 "226c32336d717f06bd3258810b650ca2236fccdc934facd157746ab9db858994"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aosguard-darwin-arm64"
      sha256 "fc1fc425ab6960f66677bdfa6886b0654ec6dfe9fc5adcc5ce993c65b0640a69"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "52b2be56dce267eed19384e3e43a25473881e97ee68fbdceee01540e85e67017"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aos-linux-amd64"
      sha256 "3da6710bcda65fc5e4e01fba6c94aedc5fdb71e16c468ed9ea39e571a22d8d90"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aoscompose-linux-amd64"
        sha256 "3da6710bcda65fc5e4e01fba6c94aedc5fdb71e16c468ed9ea39e571a22d8d90"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aosguard-linux-amd64"
        sha256 "e1ad9a9a8a51b15aeb8cd0c7e2b948aa191179032ce9a298d7a7bf480c34fee8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/treehouse-linux-amd64"
        sha256 "cd0721c030be9129534e399165c2e0cd24b22a9f1117a55eddd093adcc4a2522"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aos-linux-arm64"
      sha256 "aa4a94fec4340e0ab226251502ef6caaaafec77b6f07df935df4bcc8c350758a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aoscompose-linux-arm64"
        sha256 "aa4a94fec4340e0ab226251502ef6caaaafec77b6f07df935df4bcc8c350758a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/aosguard-linux-arm64"
        sha256 "2a63deddf0d5abca4952e81744a78c79c3425ad12a665ca6c93938c5e674b82d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1041.0/treehouse-linux-arm64"
        sha256 "d4ea1656d16bc5e61ff16702bac171ee8a3c46ca300ff50ecd7bdb91f3edb693"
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
