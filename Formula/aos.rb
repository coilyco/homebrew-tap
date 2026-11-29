class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.715.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aos-darwin-arm64"
    sha256 "8399e579a4bd4bec072b896a63863e76938c58ba0494d8309a37a7eb73b57971"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aoscompose-darwin-arm64"
      sha256 "8399e579a4bd4bec072b896a63863e76938c58ba0494d8309a37a7eb73b57971"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aosguard-darwin-arm64"
      sha256 "2a5678f61701a8af18b1fbc953eb1fbfe8e45ba35a082cbe78a3b67a394a839f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0ab8506e3a0f37bb69755b4b421f7bf8ac002091802376eddfe76264106904e9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aos-linux-amd64"
      sha256 "f1485675ea3f613878ad67b59598e911e1cd3b18d3b34dcc81915e7f748f9aba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aoscompose-linux-amd64"
        sha256 "f1485675ea3f613878ad67b59598e911e1cd3b18d3b34dcc81915e7f748f9aba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aosguard-linux-amd64"
        sha256 "483648464f26a4e4f079e6b40885cbbb7f9d57fb2494e296c44285476f7d4158"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/treehouse-linux-amd64"
        sha256 "bfc06671bd3c15e4f59bfbaf023e115ff8e597c00d9ef0193561825bf8f4c758"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aos-linux-arm64"
      sha256 "64ecaabe5a70892d8b61deabf0e38d81ff5193aa49c6dd466f0ba4df58ba7cf1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aoscompose-linux-arm64"
        sha256 "64ecaabe5a70892d8b61deabf0e38d81ff5193aa49c6dd466f0ba4df58ba7cf1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/aosguard-linux-arm64"
        sha256 "19d88e64de2e0a0e9e663a16d7f30e8c77eaca8fd36918625fbbfb9f711ad17f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.715.0/treehouse-linux-arm64"
        sha256 "71c0d55ff6a1bce8943a4d3051ea4c5ca7e15f06c7abb5885bd37e4b7a2cc474"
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
