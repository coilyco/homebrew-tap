class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.699.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aos-darwin-arm64"
    sha256 "001061ba43a4f3aa730497c1c6d7ec97fe0f4aa85e047caee9570e7c0fe0512d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aoscompose-darwin-arm64"
      sha256 "001061ba43a4f3aa730497c1c6d7ec97fe0f4aa85e047caee9570e7c0fe0512d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aosguard-darwin-arm64"
      sha256 "a775a732282d34727446509563845da85c3ec01c5823a983ed16f87c3575ce0b"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "38b0de87d44cc9e773ae610fd4e94ba956ba57031973016158b000fa220e80e8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aos-linux-amd64"
      sha256 "02d5ec0c772a1458a00e299f6ff5f7b4c888b26de12aa55db06cd547d741f951"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aoscompose-linux-amd64"
        sha256 "02d5ec0c772a1458a00e299f6ff5f7b4c888b26de12aa55db06cd547d741f951"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aosguard-linux-amd64"
        sha256 "0d63221b8a3715ef5749f02596ae51c09af9ec538be57dedf2ec14bf59275478"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aterm-linux-amd64"
        sha256 "2e5abc49f9cb64bc175eb5d6d006883b4e2c1769ff40bf97ad86ee5f80284881"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aos-linux-arm64"
      sha256 "f26d4a24b739a6fba4bcd9f28b1bb59c63fc59fd2649179999f78adc173878c9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aoscompose-linux-arm64"
        sha256 "f26d4a24b739a6fba4bcd9f28b1bb59c63fc59fd2649179999f78adc173878c9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aosguard-linux-arm64"
        sha256 "43dc281df4dcb4f380fa4760999aa745ea86552baf6773944ff5a61be772b68c"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.699.0/aterm-linux-arm64"
        sha256 "571112e5f37d721d617f7a201f2aeb939220978a3f18b869b12a7a4dee76860d"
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
