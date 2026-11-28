class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.667.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aos-darwin-arm64"
    sha256 "9cac17f9f29d2461b6ef708c56d72af2449d9ae2bab1b429ab9654bea1087305"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aoscompose-darwin-arm64"
      sha256 "9cac17f9f29d2461b6ef708c56d72af2449d9ae2bab1b429ab9654bea1087305"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aosguard-darwin-arm64"
      sha256 "bcebe401cdb2450bf36d2f873779c3ffedb14f5de125543b5c90d5a063aa397c"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "95a3473c5345fa01889fed9438559e403ff81cf5969bb22ad122f55d6ccdb76f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aos-linux-amd64"
      sha256 "0479af991ecffcd3e99aee5fbd935fd9e91bd942af72bd4b191d576b27b19b75"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aoscompose-linux-amd64"
        sha256 "0479af991ecffcd3e99aee5fbd935fd9e91bd942af72bd4b191d576b27b19b75"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aosguard-linux-amd64"
        sha256 "7e2229fde93c1bb85824b680a96370c86fd629197d4feaca786363082b9e1549"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aterm-linux-amd64"
        sha256 "5ec43d0727645b9a36e7dfd2e79ade3bd73cfdd1dedb103afbe086d5164833c6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aos-linux-arm64"
      sha256 "7c1757a87450c465d9c957b93286a248a90bdd2b01030b6256a2b4d317d0f5e5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aoscompose-linux-arm64"
        sha256 "7c1757a87450c465d9c957b93286a248a90bdd2b01030b6256a2b4d317d0f5e5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aosguard-linux-arm64"
        sha256 "43d284399bc720d2deb91a0dff91d561ac7b210820cc87ee4c49fb9ab310cc60"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.667.0/aterm-linux-arm64"
        sha256 "a0886b9fafbd51108a3fa357b4c45fc98778cb04387af751d405f0123df57f87"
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
