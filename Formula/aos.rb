class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.745.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aos-darwin-arm64"
    sha256 "97401f38dac66d62a84f505ca148709896494382bb31426972bca7fb787c043e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aoscompose-darwin-arm64"
      sha256 "97401f38dac66d62a84f505ca148709896494382bb31426972bca7fb787c043e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aosguard-darwin-arm64"
      sha256 "6d605903e7c59ee1e3784d6154edd7a5fae8f2891eb74309b112b3fa785b696f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bf41823169719fe998d6763a52179b406c72c5601431e54b7043b74c8fb8be77"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aos-linux-amd64"
      sha256 "41f264e56a7e18355155616803c6e1c6e1785d8bd04d8245bbef1682233f3211"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aoscompose-linux-amd64"
        sha256 "41f264e56a7e18355155616803c6e1c6e1785d8bd04d8245bbef1682233f3211"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aosguard-linux-amd64"
        sha256 "5773dd6ad40051915ce9f0f18d2e44b728535509289b8c0c33a26d523696cdfa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/treehouse-linux-amd64"
        sha256 "76b4ea49004c55e0aebc05588fd624a559a06f26b6ada2e344a9ce75839b64aa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aos-linux-arm64"
      sha256 "06390cec13de623136e0bacf3e4070bc67c9a86bd14e47d291495b793fa7915f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aoscompose-linux-arm64"
        sha256 "06390cec13de623136e0bacf3e4070bc67c9a86bd14e47d291495b793fa7915f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/aosguard-linux-arm64"
        sha256 "6aa75007584dd35bb4fd4be7fc3c39bd471ca890edab17e95bd71d6e156d6761"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.745.0/treehouse-linux-arm64"
        sha256 "6ff592db8b9f07a07efbf4af21303f508fe81b0c130564db76f8c300f7bad873"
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
