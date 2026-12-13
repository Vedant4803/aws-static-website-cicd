// UC11 Static Website CI/CD - Interactive Demo
// Enhanced for College Exam Demonstration

document.addEventListener('DOMContentLoaded', function() {
    console.log('UC11 CI/CD Demo Initialized');
    
    // Initialize all interactive features
    initializeAnimations();
    initializeServiceToggles();
    initializeFlowAnimation();
    initializeCopyButtons();
    updateEnvironmentBadge();
    startDeploymentCounter();
});

// Animate the deployment flow
function animateFlow() {
    const steps = document.querySelectorAll('.flow-step');
    const arrows = document.querySelectorAll('.flow-arrow');
    
    // Reset all steps
    steps.forEach(step => {
        step.style.opacity = '0.3';
        step.style.transform = 'scale(0.95)';
    });
    
    arrows.forEach(arrow => {
        arrow.style.opacity = '0.2';
    });
    
    // Animate each step sequentially
    let delay = 0;
    steps.forEach((step, index) => {
        setTimeout(() => {
            step.style.opacity = '1';
            step.style.transform = 'scale(1)';
            step.style.transition = 'all 0.5s cubic-bezier(0.68, -0.55, 0.265, 1.55)';
            
            // Animate arrow after step
            if (arrows[index]) {
                setTimeout(() => {
                    arrows[index].style.opacity = '1';
                    arrows[index].style.transition = 'opacity 0.3s ease';
                }, 200);
            }
            
            // Add pulse effect
            step.classList.add('pulse');
            setTimeout(() => step.classList.remove('pulse'), 600);
            
        }, delay);
        delay += 800;
    });
    
    // Show completion message
    setTimeout(() => {
        showNotification('Deployment flow completed successfully!', 'success');
    }, delay);
}

// Initialize automatic flow animation on page load
function initializeFlowAnimation() {
    // Run once after page loads
    setTimeout(() => {
        animateFlow();
    }, 1000);
    
    // Add click handler to restart animation
    const flowSection = document.querySelector('.architecture-flow');
    if (flowSection) {
        const replayButton = document.createElement('button');
        replayButton.className = 'replay-btn';
        replayButton.innerHTML = '🔄 Replay Flow';
        replayButton.onclick = animateFlow;
        flowSection.appendChild(replayButton);
    }
}

// Toggle service details
function toggleService(serviceId) {
    const serviceBoxes = document.querySelectorAll('.service-box');
    const targetBox = document.getElementById(serviceId);
    
    if (!targetBox) return;
    
    // Remove active class from all boxes
    serviceBoxes.forEach(box => {
        if (box.id !== serviceId) {
            box.classList.remove('active');
        }
    });
    
    // Toggle active state
    targetBox.classList.toggle('active');
    
    // Show service details
    if (targetBox.classList.contains('active')) {
        showServiceDetails(serviceId);
    }
}

// Show detailed information about a service
function showServiceDetails(serviceId) {
    const serviceInfo = {
        's3': {
            name: 'Amazon S3',
            purpose: 'Static content storage',
            features: ['Versioning enabled', 'Encryption at rest', 'Lifecycle policies', 'Multi-environment buckets'],
            status: '✅ Active'
        },
        'cloudfront': {
            name: 'Amazon CloudFront',
            purpose: 'Global content delivery',
            features: ['HTTPS enabled', 'Origin Access Control', 'Edge caching', 'Custom error pages'],
            status: '✅ Active'
        },
        'codepipeline': {
            name: 'AWS CodePipeline',
            purpose: 'CI/CD automation',
            features: ['GitHub integration', 'Automated builds', 'Multi-stage deployment', 'Rollback capability'],
            status: '✅ Active'
        },
        'codebuild': {
            name: 'AWS CodeBuild',
            purpose: 'Build & test automation',
            features: ['Docker-based builds', 'Custom buildspec', 'Artifact management', 'Build logs'],
            status: '✅ Active'
        },
        'iam': {
            name: 'AWS IAM',
            purpose: 'Security & access control',
            features: ['Least privilege policies', 'Service roles', 'Cross-account access', 'MFA support'],
            status: '✅ Active'
        },
        'cloudwatch': {
            name: 'Amazon CloudWatch',
            purpose: 'Monitoring & logging',
            features: ['Pipeline metrics', 'Build logs', 'Custom alarms', 'Dashboard views'],
            status: '✅ Active'
        }
    };
    
    const info = serviceInfo[serviceId];
    if (!info) return;
    
    const detailsHTML = `
        <div class="service-details-popup">
            <div class="service-details-content">
                <button class="close-btn" onclick="closeServiceDetails()">×</button>
                <h3>${info.name}</h3>
                <p class="service-purpose"><strong>Purpose:</strong> ${info.purpose}</p>
                <div class="service-status">${info.status}</div>
                <h4>Key Features:</h4>
                <ul class="feature-list">
                    ${info.features.map(f => `<li>✓ ${f}</li>`).join('')}
                </ul>
            </div>
        </div>
    `;
    
    // Remove existing popup if any
    const existingPopup = document.querySelector('.service-details-popup');
    if (existingPopup) {
        existingPopup.remove();
    }
    
    // Add new popup
    document.body.insertAdjacentHTML('beforeend', detailsHTML);
    
    // Animate in
    setTimeout(() => {
        const popup = document.querySelector('.service-details-popup');
        if (popup) popup.style.opacity = '1';
    }, 10);
}

// Close service details popup
function closeServiceDetails() {
    const popup = document.querySelector('.service-details-popup');
    if (popup) {
        popup.style.opacity = '0';
        setTimeout(() => popup.remove(), 300);
    }
}

// Initialize service toggle interactions
function initializeServiceToggles() {
    const serviceBoxes = document.querySelectorAll('.service-box');
    serviceBoxes.forEach(box => {
        box.addEventListener('click', function() {
            toggleService(this.id);
        });
    });
}

// Copy command to clipboard
function copyCommand(command) {
    const tempInput = document.createElement('textarea');
    tempInput.value = command;
    tempInput.style.position = 'absolute';
    tempInput.style.left = '-9999px';
    document.body.appendChild(tempInput);
    tempInput.select();
    
    try {
        document.execCommand('copy');
        showNotification('Command copied to clipboard!', 'success');
    } catch (err) {
        showNotification('Failed to copy command', 'error');
    }
    
    document.body.removeChild(tempInput);
}

// Initialize copy buttons for commands
function initializeCopyButtons() {
    // Add copy buttons to environment cards
    const envCards = document.querySelectorAll('.env-card');
    envCards.forEach(card => {
        const url = card.querySelector('.env-url')?.textContent;
        if (url && url !== 'Deploying...') {
            const copyBtn = document.createElement('button');
            copyBtn.className = 'copy-url-btn';
            copyBtn.innerHTML = '📋 Copy URL';
            copyBtn.onclick = () => copyCommand(url);
            card.querySelector('.env-actions')?.appendChild(copyBtn);
        }
    });
}

// Show notification toast
function showNotification(message, type = 'info') {
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.textContent = message;
    
    document.body.appendChild(notification);
    
    // Animate in
    setTimeout(() => {
        notification.style.transform = 'translateX(0)';
        notification.style.opacity = '1';
    }, 10);
    
    // Remove after 3 seconds
    setTimeout(() => {
        notification.style.transform = 'translateX(400px)';
        notification.style.opacity = '0';
        setTimeout(() => notification.remove(), 300);
    }, 3000);
}

// Update environment badge dynamically
function updateEnvironmentBadge() {
    // Detect environment from URL or use default
    const isProduction = window.location.hostname.includes('d2t1o7rn5gvvjo') || 
                        window.location.hostname.includes('production');
    const isStaging = window.location.hostname.includes('d16rg9xcky2cfe') || 
                     window.location.hostname.includes('staging');
    
    const badge = document.querySelector('.env-badge');
    if (badge) {
        if (isProduction) {
            badge.textContent = '🚀 Production Environment';
            badge.style.background = 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)';
        } else if (isStaging) {
            badge.textContent = '🔧 Staging Environment';
            badge.style.background = 'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)';
        }
    }
}

// Animated deployment counter
function startDeploymentCounter() {
    const stats = [
        { id: 'deployments-count', target: 42, suffix: '+' },
        { id: 'uptime-count', target: 99.9, suffix: '%', decimals: 1 },
        { id: 'response-count', target: 45, suffix: 'ms' }
    ];
    
    stats.forEach(stat => {
        const element = document.getElementById(stat.id);
        if (!element) return;
        
        let current = 0;
        const increment = stat.target / 50;
        const timer = setInterval(() => {
            current += increment;
            if (current >= stat.target) {
                current = stat.target;
                clearInterval(timer);
            }
            
            const displayValue = stat.decimals 
                ? current.toFixed(stat.decimals) 
                : Math.floor(current);
            element.textContent = displayValue + stat.suffix;
        }, 30);
    });
}

// Initialize particle animation
function initializeAnimations() {
    createParticles();
    animateGradients();
}

// Create floating particles for visual effect
function createParticles() {
    const hero = document.querySelector('.hero');
    if (!hero) return;
    
    for (let i = 0; i < 20; i++) {
        const particle = document.createElement('div');
        particle.className = 'particle';
        particle.style.left = Math.random() * 100 + '%';
        particle.style.top = Math.random() * 100 + '%';
        particle.style.animationDelay = Math.random() * 3 + 's';
        particle.style.animationDuration = (Math.random() * 3 + 2) + 's';
        hero.appendChild(particle);
    }
}

// Animate gradient backgrounds
function animateGradients() {
    const gradientElements = document.querySelectorAll('.gradient-bg');
    gradientElements.forEach(el => {
        let hue = 0;
        setInterval(() => {
            hue = (hue + 1) % 360;
            el.style.filter = `hue-rotate(${hue}deg)`;
        }, 50);
    });
}

// Smooth scroll to sections
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function(e) {
        e.preventDefault();
        const target = document.querySelector(this.getAttribute('href'));
        if (target) {
            target.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    });
});

// Add intersection observer for scroll animations
const observerOptions = {
    threshold: 0.1,
    rootMargin: '0px 0px -100px 0px'
};

const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
        if (entry.isIntersecting) {
            entry.target.classList.add('visible');
        }
    });
}, observerOptions);

// Observe all sections
document.querySelectorAll('section').forEach(section => {
    section.classList.add('fade-in');
    observer.observe(section);
});

// Add keyboard shortcuts for demo
document.addEventListener('keydown', (e) => {
    // Press 'F' to trigger flow animation
    if (e.key === 'f' || e.key === 'F') {
        animateFlow();
    }
    
    // Press 'ESC' to close popups
    if (e.key === 'Escape') {
        closeServiceDetails();
    }
});

// Log system info for demonstration
console.log('%c🚀 UC11 CI/CD System', 'color: #667eea; font-size: 20px; font-weight: bold;');
console.log('%cAWS Multi-Environment Deployment', 'color: #4ade80; font-size: 14px;');
console.log('Region: ap-south-1 (Mumbai)');
console.log('Environments: Staging + Production');
console.log('Pipeline Status: ✅ Active');
console.log('Press F to replay deployment flow');
