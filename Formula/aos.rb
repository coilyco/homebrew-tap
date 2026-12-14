class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.892.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aos-darwin-arm64"
    sha256 "564654c0198e883fa447cc3615e1619fcf09cd11f95495bbbc55529fe0fc32e4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aoscompose-darwin-arm64"
      sha256 "564654c0198e883fa447cc3615e1619fcf09cd11f95495bbbc55529fe0fc32e4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aosguard-darwin-arm64"
      sha256 "2ee4acb7ca22b0d40fec08f16fa73a88ce3871dd0febecf395a08bdb1cbb6551"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9f10054398719dabd1fa5aa946acce2d10aa6082439da8512321bbfb92aac4c7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aos-linux-amd64"
      sha256 "356f9d4b8891e0f287b57d110e1d06c7f7761b82637c64afad46cf9ba96216da"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aoscompose-linux-amd64"
        sha256 "356f9d4b8891e0f287b57d110e1d06c7f7761b82637c64afad46cf9ba96216da"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aosguard-linux-amd64"
        sha256 "a6b4f282b942f4fdf5447f62beab5b4bdc5197ac8792b79c59f9d8a35cc57c50"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/treehouse-linux-amd64"
        sha256 "e7563a80592da6b2e4c5b634cb6dedae63abadce082759474dba20c782c39df8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aos-linux-arm64"
      sha256 "992135a78989e6336bad9d0d66ede422398b0a6552a140c77804f9e9710e03c5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aoscompose-linux-arm64"
        sha256 "992135a78989e6336bad9d0d66ede422398b0a6552a140c77804f9e9710e03c5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/aosguard-linux-arm64"
        sha256 "50694cf915f6ab63c0f9838c4e99571c611c693d065d099e60e835d03d17b7a2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.892.0/treehouse-linux-arm64"
        sha256 "95cde2833e74141248456f320bc41e0950e2b6220bba285c70429dec4223cc4d"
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
