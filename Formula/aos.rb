class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.921.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aos-darwin-arm64"
    sha256 "db19689cc92ff5dfc2fcf0cc3ab9f511048a69120c0fc29016e7db1d9928c45e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aoscompose-darwin-arm64"
      sha256 "db19689cc92ff5dfc2fcf0cc3ab9f511048a69120c0fc29016e7db1d9928c45e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aosguard-darwin-arm64"
      sha256 "b70e319fb84281071ba7a32a726e1d8ad859a2c7904b00dbcaf34db26b522eec"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c97bff1eb0f7dcd4a9d87371bbdd2a87ea163ccbabe1b5f765f1ddd8405e0458"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aos-linux-amd64"
      sha256 "3f4bf571dbefc1eafe2c3cfbc4d18dde1dcbdac2437fc55f35695f00f341ba34"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aoscompose-linux-amd64"
        sha256 "3f4bf571dbefc1eafe2c3cfbc4d18dde1dcbdac2437fc55f35695f00f341ba34"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aosguard-linux-amd64"
        sha256 "d35fb9518d42a77433e16a005d6a4c553b35e363f2f812a5e7f4996a1048c75b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/treehouse-linux-amd64"
        sha256 "1c4aafd96b67e9fffb967424e9a3c9e09759348c7a91ad236ea18d21ee74ea07"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aos-linux-arm64"
      sha256 "728d34ac0b057e1f0c381c9ac1fadeb372f0d585187a32c9166d5c701a806753"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aoscompose-linux-arm64"
        sha256 "728d34ac0b057e1f0c381c9ac1fadeb372f0d585187a32c9166d5c701a806753"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/aosguard-linux-arm64"
        sha256 "08ce2ae2875579b602a4f18ac7b4dd762e0231098d70db4d8b0c9167e058366a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.921.0/treehouse-linux-arm64"
        sha256 "4053517adf71c590291f13ea677ff354e5edbb42e15bdcb9a1a927ed4fee2035"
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
