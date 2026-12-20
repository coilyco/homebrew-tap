class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.980.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aos-darwin-arm64"
    sha256 "57b5ebc4de0f4fcf98ea1578d5bd093c8214e9dc112610bf5fbc332796e51405"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aoscompose-darwin-arm64"
      sha256 "57b5ebc4de0f4fcf98ea1578d5bd093c8214e9dc112610bf5fbc332796e51405"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aosguard-darwin-arm64"
      sha256 "046f140b1c724c55babb285e685c58eb7e3c4fe5267fb60accf849e97f48775e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9363ceb186b84a0a6b15d3df1609b3bb9fe1ba6573113756ab830c525db31587"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aos-linux-amd64"
      sha256 "3766fb0a382ee598f09403ecd53eea3fdc7345cb9b7f850ed2a635750467aaf6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aoscompose-linux-amd64"
        sha256 "3766fb0a382ee598f09403ecd53eea3fdc7345cb9b7f850ed2a635750467aaf6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aosguard-linux-amd64"
        sha256 "3c407043b431817ff41030d56cb257f458baf1d695fedd6298bf715a48c70981"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/treehouse-linux-amd64"
        sha256 "1acdffca14329617cddce4553cbc305dfa0a91abeb09dbde3e69db0b1c8fd27d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aos-linux-arm64"
      sha256 "72c2df85749f330fad9251687449e48b48d9b2537f040437ec261d7ee54b91d7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aoscompose-linux-arm64"
        sha256 "72c2df85749f330fad9251687449e48b48d9b2537f040437ec261d7ee54b91d7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/aosguard-linux-arm64"
        sha256 "4abe314a8142e897f359b425d031c27b5000c663832e4ce99524c6e3ee0d658f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.980.0/treehouse-linux-arm64"
        sha256 "c2fb5b67f77ee4831d2aaaa96e1da5a34943de8f8b2d105efb9deaf30466fadd"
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
