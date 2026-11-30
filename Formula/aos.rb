class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.721.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aos-darwin-arm64"
    sha256 "a7de6fec37255903667fc0638279a1719042ce3e7087bdbecc5b337d67632f25"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aoscompose-darwin-arm64"
      sha256 "a7de6fec37255903667fc0638279a1719042ce3e7087bdbecc5b337d67632f25"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aosguard-darwin-arm64"
      sha256 "e2d7cbb54d253a3b7e3a7206414e1e624178fd6eeaea8896ae6e13af84c93c5e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f3e194f84c08bc37ffe647d850d8290d573d606b6c56ee2d01bf3df2a452b0af"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aos-linux-amd64"
      sha256 "fb5679b9774342a8d4fdff50b341a3253cf3b19d4d64d77bca84a6aebc8bce1f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aoscompose-linux-amd64"
        sha256 "fb5679b9774342a8d4fdff50b341a3253cf3b19d4d64d77bca84a6aebc8bce1f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aosguard-linux-amd64"
        sha256 "bddccbdeddc85b31f59041a9fed999f41b33f0231f14b538ec804d2f67c362cd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/treehouse-linux-amd64"
        sha256 "f26cad5b43d7140c26ff042399abccd4ac101838bcca361ad3fb628de3150996"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aos-linux-arm64"
      sha256 "44cce7047964e2c1b2f0aa9bceeab1aa7c24ae8c4550f45a19acd15c4f9a01e8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aoscompose-linux-arm64"
        sha256 "44cce7047964e2c1b2f0aa9bceeab1aa7c24ae8c4550f45a19acd15c4f9a01e8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/aosguard-linux-arm64"
        sha256 "e12108188b831d6d92e8fdb9c133bb15bed810ee692af7c2960eff77826b50a8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.721.0/treehouse-linux-arm64"
        sha256 "1da1f574bd896b21b8f41c667bdfc72e403d72316be3a1e2de3df3ade6045700"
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
