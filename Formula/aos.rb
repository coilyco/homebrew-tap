class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.936.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aos-darwin-arm64"
    sha256 "f2eb887215f8eff4705782bccc25810e7796a717e83586800cc9c8a9edfc1b0c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aoscompose-darwin-arm64"
      sha256 "f2eb887215f8eff4705782bccc25810e7796a717e83586800cc9c8a9edfc1b0c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aosguard-darwin-arm64"
      sha256 "08ee4e381b6d3a09f0c471f8de6bc3498bfc7a9e9c77c626a4c7f624a2bf2683"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7d64778807d3f59e3c5113cf3b97005c31930edd3b2f0881fc16b23eb4e01efa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aos-linux-amd64"
      sha256 "187ac9037e3ff41aa94f7f06de340cd5af9a20e603f197be1a304310dda355b5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aoscompose-linux-amd64"
        sha256 "187ac9037e3ff41aa94f7f06de340cd5af9a20e603f197be1a304310dda355b5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aosguard-linux-amd64"
        sha256 "2d89754a4db4f4273652ce972b0284a33776c0114fcbcd6d8c9ef5138470f5e6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/treehouse-linux-amd64"
        sha256 "1d8fc39d0f1b6bad85033a5b7cfc0f58b43919217e0eb934ae40c3b5057e8de9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aos-linux-arm64"
      sha256 "61c296b3cbb916a490a6d671766a991bb936f04d418a33aff2a6d5ea9c0f6b20"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aoscompose-linux-arm64"
        sha256 "61c296b3cbb916a490a6d671766a991bb936f04d418a33aff2a6d5ea9c0f6b20"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/aosguard-linux-arm64"
        sha256 "a0326f7d62b55b548eaa0241a00a2cf78e055bbce7dc8fda3bbced20e55dbe63"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.936.0/treehouse-linux-arm64"
        sha256 "7e21916f36c110966d0d63a2aed1ffb44cacde0ac19b64e6d8ffbb884e671014"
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
