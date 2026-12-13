class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.841.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aos-darwin-arm64"
    sha256 "20a6b3c4f0ecf4d7676266b51900c4cb39229139513c85d1c86f9c0aa4e7d939"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aoscompose-darwin-arm64"
      sha256 "20a6b3c4f0ecf4d7676266b51900c4cb39229139513c85d1c86f9c0aa4e7d939"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aosguard-darwin-arm64"
      sha256 "188356695c47220e2c0002d2f05282edf442ee19ff363b0a6c93d2fe25d277a0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "114000fc4d4a552f036d9b46bf1a2b687e8f9ceca4db4ac8d94e15b304b199a8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aos-linux-amd64"
      sha256 "8059ae0ca3578b11dfcba1e425a544d45a5ab965ab45efbcdbb1a3413e3040ef"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aoscompose-linux-amd64"
        sha256 "8059ae0ca3578b11dfcba1e425a544d45a5ab965ab45efbcdbb1a3413e3040ef"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aosguard-linux-amd64"
        sha256 "8bd7728e22174810c95e0a5124ea8b1e95377c103243e20e01b12bfe51a331c7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/treehouse-linux-amd64"
        sha256 "e846de5aec6dffdd5b75b5c8fab20cbee7cb6e9da93fcd784e70aaa2d272a9ff"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aos-linux-arm64"
      sha256 "230a1dfbfed4255099e8db2993e0428f8776a0985c2522a07d680e6e05c0414d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aoscompose-linux-arm64"
        sha256 "230a1dfbfed4255099e8db2993e0428f8776a0985c2522a07d680e6e05c0414d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/aosguard-linux-arm64"
        sha256 "e0f8704085fa6e1d9caa1b020649fff1e84d3b5c2fd15c136f0f50f081fa69e6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.841.0/treehouse-linux-arm64"
        sha256 "e3ef715b64e9ea8e086cf8e39a1f6c2ec4fe2d73025425762f3a1e2adc229a21"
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
