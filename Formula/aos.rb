class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.879.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aos-darwin-arm64"
    sha256 "d951a96f81a044fa267190e6e9e889455a3ea76ba973aae270fb99783bb50c9e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aoscompose-darwin-arm64"
      sha256 "d951a96f81a044fa267190e6e9e889455a3ea76ba973aae270fb99783bb50c9e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aosguard-darwin-arm64"
      sha256 "ec52dd57f00bb4b62f1b3473fb931aa007b52a378c6b84cd8d7998cd81d5c708"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c33973fb7920a90712c9a4f1ce58664665186bacee62c2ec9f83558022bf3f80"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aos-linux-amd64"
      sha256 "313ef8c2a90e2419745647201862695862f99e8329f344db2e9b3a8c3d0646a4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aoscompose-linux-amd64"
        sha256 "313ef8c2a90e2419745647201862695862f99e8329f344db2e9b3a8c3d0646a4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aosguard-linux-amd64"
        sha256 "c6f0f4dfa1c6095c52c6116cd0b5bc629a6fcc71212d3df7df478c4697dd69be"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/treehouse-linux-amd64"
        sha256 "a6763fc34a915e57b77690103b214314ca06d02ca0156065d07b5f2b41dfd72e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aos-linux-arm64"
      sha256 "f51736f508ab58a902e8bf4b0f851848599d4c1a7f6e853d0c08c020137e232d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aoscompose-linux-arm64"
        sha256 "f51736f508ab58a902e8bf4b0f851848599d4c1a7f6e853d0c08c020137e232d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/aosguard-linux-arm64"
        sha256 "d72285345120b2592e2debd0270b87f208243392b833759be473e717f55c6044"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.879.0/treehouse-linux-arm64"
        sha256 "97bd525fb9fa2303312d6318ca343602d25330d82b93b725a4fa5e2e0ce63848"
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
