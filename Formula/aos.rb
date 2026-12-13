class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.825.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aos-darwin-arm64"
    sha256 "2ff6ea315b1bb1c6ec098627fcc0bbc95551e3a868c9b823004ef15a3b02861a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aoscompose-darwin-arm64"
      sha256 "2ff6ea315b1bb1c6ec098627fcc0bbc95551e3a868c9b823004ef15a3b02861a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aosguard-darwin-arm64"
      sha256 "9edd73135257efaf803d8e6646786753dabcc9ea0eb350225bc8bf55deb59c68"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e72a3b58eabc23a72aee2f8f9d933bcf1c68cdd1796f0c9f4b9d910f8897c648"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aos-linux-amd64"
      sha256 "aeda1322778a799a50d3cd7c01dfbdd9b8e2968e42e4a8beaa1db57a971a183e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aoscompose-linux-amd64"
        sha256 "aeda1322778a799a50d3cd7c01dfbdd9b8e2968e42e4a8beaa1db57a971a183e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aosguard-linux-amd64"
        sha256 "47b8e315d78bba9c2e2085248b677331b1d8fce3f9973f3ee68c6c1272ab217b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/treehouse-linux-amd64"
        sha256 "a4ef7c2499e9199136390e0f91a8ce5875c45f27abbdae5635f83ba1b2f4c7e9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aos-linux-arm64"
      sha256 "7fa762972fdbe0962fa2e754cb6a7f7177290c4b85493d8f97c46d6643d5b247"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aoscompose-linux-arm64"
        sha256 "7fa762972fdbe0962fa2e754cb6a7f7177290c4b85493d8f97c46d6643d5b247"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/aosguard-linux-arm64"
        sha256 "4bcc556077a815e1545910dee40182f3bb74932a9ad0772bbcdc1fc5f4d74aa0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.825.0/treehouse-linux-arm64"
        sha256 "16928589eab6d7f1de42cd36987e84b520e212f34c385e99747de83e13a137c6"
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
