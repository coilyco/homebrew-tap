class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1044.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aos-darwin-arm64"
    sha256 "6856f3c449186560905514c66e318bd3b3b9d78ea7836b7a76a6f9da67127e50"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aoscompose-darwin-arm64"
      sha256 "6856f3c449186560905514c66e318bd3b3b9d78ea7836b7a76a6f9da67127e50"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aosguard-darwin-arm64"
      sha256 "72021f17a48a5da7f634000ea84262bbc089398612d3013d6c34b0d7018b3076"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e710f89cc239bceea2b0a818a5452e0a24093acfd57b69ded6ecb68f9572dca3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aos-linux-amd64"
      sha256 "19d387cd533dec05510c5e1f81fe0b8fd57453d38e7cc63cc2649702278daee9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aoscompose-linux-amd64"
        sha256 "19d387cd533dec05510c5e1f81fe0b8fd57453d38e7cc63cc2649702278daee9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aosguard-linux-amd64"
        sha256 "2b8b24e25780e5a54a48f5b0703c1186e61cf7364fedb615df3d3223eecfc46f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/treehouse-linux-amd64"
        sha256 "2890ffe556bee15faa97e0d9d7d9e03de34fe275d4e4a770d1b6028642b854af"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aos-linux-arm64"
      sha256 "b263fe95b59eadd0a469fe394d676db28b4bfdd0a0b3a718ec6c584550856505"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aoscompose-linux-arm64"
        sha256 "b263fe95b59eadd0a469fe394d676db28b4bfdd0a0b3a718ec6c584550856505"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/aosguard-linux-arm64"
        sha256 "e9e483a3f8d2e840ffafa43939246121e2e61e97c06036a526f7971471989b68"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1044.0/treehouse-linux-arm64"
        sha256 "73497557f193e7b9a1947fefa1c5477449be693bdd9768005768fcdfa24bf4f1"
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
