class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.758.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aos-darwin-arm64"
    sha256 "e5e0f9f81f3fa4160eec6f7eada0075b4c80c75e7e7a637f065095cbd57c3c21"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aoscompose-darwin-arm64"
      sha256 "e5e0f9f81f3fa4160eec6f7eada0075b4c80c75e7e7a637f065095cbd57c3c21"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aosguard-darwin-arm64"
      sha256 "672426c992de52f41a7a3890cba1b82e2d8c6dacc03363ae7a12fa637bd5cdca"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6121461c6f9c5b73bd03e8d597c76c5bd9466d0f70edbd9ed4b88feffd29d0e3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aos-linux-amd64"
      sha256 "072bebd6859f79089651f562b8026357f9a5cade48dc64893aea67ea0130433d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aoscompose-linux-amd64"
        sha256 "072bebd6859f79089651f562b8026357f9a5cade48dc64893aea67ea0130433d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aosguard-linux-amd64"
        sha256 "66e3de954bf1fcc011959d276cd5e0d54635bd2c880330befb334af234ef0ac3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/treehouse-linux-amd64"
        sha256 "7922747434cc634d7c1b9dfa9a32669e71f591f9e3341523dbdd7cc812dbc22d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aos-linux-arm64"
      sha256 "b5a5e3ea247dd168e73e084b24769eeab3a74eaa992c5ae06bab3c41c613fdc4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aoscompose-linux-arm64"
        sha256 "b5a5e3ea247dd168e73e084b24769eeab3a74eaa992c5ae06bab3c41c613fdc4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/aosguard-linux-arm64"
        sha256 "2c05cfdf6f3bb4a6ef02ad337f2ecafc00b0a42bea0e650d59f15108cdfba4be"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.758.0/treehouse-linux-arm64"
        sha256 "78cb01bcc5fd6a601f4bf4f451155cd79ef8de8727616cd02228e4838176f1ac"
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
