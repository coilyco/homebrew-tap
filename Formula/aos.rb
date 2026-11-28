class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.660.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aos-darwin-arm64"
    sha256 "be4277f4b51dcbabbdcf3b03ce5de1caf9dc920d03ea3fb45638dfd70d6e2959"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aoscompose-darwin-arm64"
      sha256 "be4277f4b51dcbabbdcf3b03ce5de1caf9dc920d03ea3fb45638dfd70d6e2959"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aosguard-darwin-arm64"
      sha256 "bc2ff1acbbb04862219f41917fe9696fa33bc824e523d7614eb4aac949017285"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "677afdb8119c649c3c3e9263ac73afcef11eb4da16aebd4d42ce9aff6d2a6e0e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aos-linux-amd64"
      sha256 "0a95f4a25b678e59a19656ecdeefd36990ece151c405899d648faa80e8f47466"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aoscompose-linux-amd64"
        sha256 "0a95f4a25b678e59a19656ecdeefd36990ece151c405899d648faa80e8f47466"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aosguard-linux-amd64"
        sha256 "51536da35160cdbfff5f3896ea258877e21eb771fec05a060369fd0c5bc233b0"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aterm-linux-amd64"
        sha256 "e8b886f5f12a10ab4490a3a9557ba90fac3cd8c6f44b32f9c9c8a43733174e9d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aos-linux-arm64"
      sha256 "8b2888d28ac073fa740b8420767ec1920faa3e3e61752e404fe1f405460e4c67"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aoscompose-linux-arm64"
        sha256 "8b2888d28ac073fa740b8420767ec1920faa3e3e61752e404fe1f405460e4c67"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aosguard-linux-arm64"
        sha256 "6470d481b318e0df3269762a5a6df08c2005bacdf159588f0840c6a1f28f5bad"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.660.0/aterm-linux-arm64"
        sha256 "c7d46df08c4f0205eb00afeb314cb8df98cb7eef1a231658e799d3ca4c377384"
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
