// Verify that we can't connect directly to anthropic.com
// Verify that we can connect to anthropic.com by way of the proxy
// Verify that we can't connect to registry.npmjs.org, even by way of the proxy

(async () => {
    try {
        // A HEAD request is ideal for checking accessibility
        const response = await fetch('https://anthropic.com', { method: 'HEAD' });
        if (response.ok) {
            console.log('anthropic.com is accessible');
        } else {
            console.log('Received status:', response.status);
        }
    } catch (error) {
        console.error('Error accessing anthropic.com:', error);
    }
})();
