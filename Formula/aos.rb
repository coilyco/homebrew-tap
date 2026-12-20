class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.989.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aos-darwin-arm64"
    sha256 "69f2d6d0544228e305da03683b905d6f787a7019b9ab96cc1fa00026202ea033"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aoscompose-darwin-arm64"
      sha256 "69f2d6d0544228e305da03683b905d6f787a7019b9ab96cc1fa00026202ea033"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aosguard-darwin-arm64"
      sha256 "e6cfff8cf91407c245df3657de74b8ed79cd720244365defd30250fe9bf8a0f8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b36d64ee6885075d6941d377e2e70c16411e81377d6b51c1218d1fe7392b2743"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aos-linux-amd64"
      sha256 "78e4eb752a3751a70dea949c545203982975635d6b25e69e6d78afc72cd39504"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aoscompose-linux-amd64"
        sha256 "78e4eb752a3751a70dea949c545203982975635d6b25e69e6d78afc72cd39504"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aosguard-linux-amd64"
        sha256 "da295bc70c388c9c3f24b3efcc9ba92f7fabd9955b20cc4668dd6c266896bdfa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/treehouse-linux-amd64"
        sha256 "2bac96b256b47d69049884767e50b0dc933465b23ae19d377edb02c0ce259ed6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aos-linux-arm64"
      sha256 "aae5010486f6a5acc8347f23d14d1caa0c5d2c9a50cab4aec1bcf3f350ed5dab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aoscompose-linux-arm64"
        sha256 "aae5010486f6a5acc8347f23d14d1caa0c5d2c9a50cab4aec1bcf3f350ed5dab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/aosguard-linux-arm64"
        sha256 "de53ea2d49fbec4582a1b445c62f7ad10e8d81eacc86aa6176ebc3f576a2cda7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.989.0/treehouse-linux-arm64"
        sha256 "2b14ff1d368c48c241188832e40e352348ed51be4520fea84bf59f669daaa865"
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
